#!/usr/bin/env ruby
# frozen_string_literal: true

# Draws the pictures shown when a product page is shared, assets/share/NAME-LANGUAGE.jpg,
# and writes their new addresses into the pages.
# Run: ruby script/make_share_pictures.rb [tagivy-en ...]
#
# The name and headline come from the page's og:image:alt ("Name: headline"). Only the line
# breaks, the small line and the screenshot are set below. For a new app, copy the og: and
# twitter: tags of another product page, then add the app to STYLES and PICTURES.
#
# Needs rsvg-convert, ImageMagick and the fonts Inter and Noto Sans CJK SC:
#   brew install librsvg imagemagick font-inter font-noto-sans-cjk-sc
#   apt install librsvg2-bin imagemagick fonts-inter fonts-noto-cjk

require "base64"
require "cgi"
require "digest"
require "open3"
require "tmpdir"

Encoding.default_external = Encoding::UTF_8
Encoding.default_internal = Encoding::UTF_8

ROOT = File.expand_path("..", __dir__)
WIDTH = 1200
HEIGHT = 630

# size: the screenshot in pixels.
# shot: the part of the screenshot to show, [x, y, width, height] in its own pixels.
# place: [x, y, width] on the picture; what does not fit runs off the edge.
# radius: corners cut off the shot, on the picture. frame: draw a phone edge around it.
STYLES = {
  "tagivy" => { background: "#edf6ff", accent: "#0969da", size: [1600, 920], shot: [0, 0, 1600, 920], place: [656, 88, 1150], radius: 14 },
  # The old home screenshots say "Unavailable" for this year's change, so the shot ends above that line.
  "assetly" => { background: "#f2f0ff", accent: "#5b58e8", size: [828, 1799], shot: [0, 0, 828, 694], place: [650, 212, 500], radius: 54, frame: true },
  # The phone is already drawn on this background.
  "dawnary" => { background: "#f4f0e7", accent: "#8f541e", size: [736, 1600], shot: [0, 400, 736, 790], place: [620, 32, 580], radius: 0 }
}.freeze

PICTURES = {
  "tagivy-en" => { screenshot: "tagivy-main.jpg", lines: ["Nimble video tagging.", "A powerful alternative", "to Finder."], size: 52, small: "macOS · Free and open source" },
  "tagivy-zh" => { screenshot: "tagivy-main.jpg", lines: ["灵巧的视频标签工具，", "Finder 的强力替代。"], size: 54, small: "macOS · 免费开源" },
  "assetly-en" => { screenshot: "assetly-en-home.jpg", lines: ["Put your assets,", "liabilities, and", "cash flow back into", "one complete picture."], size: 50, small: "For iPhone" },
  "assetly-zh" => { screenshot: "assetly-zh-home.jpg", lines: ["把资产、负债", "与现金流放回", "同一张全景图。"], size: 68, small: "iPhone 应用" },
  "dawnary-en" => { screenshot: "dawnary-en-iphone-01.jpg", lines: ["A quiet, private", "place for everyday", "writing."], size: 60, small: "iPhone, iPad, and Mac" },
  "dawnary-zh" => { screenshot: "dawnary-zh-iphone-01.jpg", lines: ["让记录回到", "安静、私人的", "日常。"], size: 68, small: "iPhone、iPad 与 Mac" }
}.freeze

LEFT = 72
FONTS = "Inter, 'Noto Sans CJK SC'"

def run(*command, input: nil)
  output, status = Open3.capture2(*command, stdin_data: input.to_s, binmode: true)
  abort "#{command.first} failed" unless status.success?
  output
rescue Errno::ENOENT
  abort "#{command.first} is not installed, see the top of this file"
end

def page_path(name)
  product, _, language = name.rpartition("-")
  language == "en" ? "#{product}/index.html" : "#{language}/#{product}/index.html"
end

def icon(name)
  "#{name.rpartition("-").first}-icon.png"
end

def embed(path)
  type = path.end_with?(".png") ? "png" : "jpeg"
  "data:image/#{type};base64,#{Base64.strict_encode64(File.binread(File.join(ROOT, "assets", path)))}"
end

def svg(name, title, picture, style)
  chinese = name.end_with?("-zh")
  size = picture[:size]
  leading = (size * (chinese ? 1.3 : 1.14)).round
  # Icon and name, headline and small line are centred as one block.
  top = (HEIGHT - (64 + 40 + picture[:lines].size * leading + 34 + 26)) / 2
  baseline = top + 64 + 40 + (size * 0.86).round
  headline = picture[:lines].each_with_index.map do |line, index|
    %(<text x="#{LEFT}" y="#{baseline + index * leading}" font-size="#{size}" font-weight="#{chinese ? 700 : 650}" letter-spacing="#{chinese ? 0 : -0.025 * size}" fill="#1b1b18">#{CGI.escapeHTML(line)}</text>)
  end
  small = top + 64 + 40 + picture[:lines].size * leading + 34 + 20

  x, y, width = style[:place]
  shot_x, shot_y, shot_width, shot_height = style[:shot]
  scale = width.to_f / shot_width
  height = shot_height * scale
  # Rounded shots without a frame get a hairline; framed shots a phone edge that runs off the picture.
  edge = style[:frame] ? 10 : 1
  outline = style[:radius].zero? ? "" : <<~SVG
    <rect x="#{x - edge}" y="#{y - edge}" width="#{width + 2 * edge}" height="#{height + 2 * edge + (style[:frame] ? 200 : 0)}" rx="#{style[:radius] + edge}" fill="#1b1b18" fill-opacity="#{style[:frame] ? 1 : 0.14}" filter="url(#shadow)"/>
  SVG

  <<~SVG
    <svg xmlns="http://www.w3.org/2000/svg" width="#{WIDTH}" height="#{HEIGHT}" viewBox="0 0 #{WIDTH} #{HEIGHT}" font-family="#{FONTS}" xml:lang="#{chinese ? "zh-CN" : "en"}">
      <defs>
        <filter id="shadow" x="-20%" y="-20%" width="140%" height="140%"><feDropShadow dx="0" dy="18" stdDeviation="26" flood-color="#1b1b18" flood-opacity="0.2"/></filter>
        <clipPath id="shot"><rect x="#{x}" y="#{y}" width="#{width}" height="#{height + (style[:frame] ? 200 : 0)}" rx="#{style[:radius]}"/></clipPath>
        <clipPath id="crop"><rect x="#{x}" y="#{y}" width="#{width}" height="#{height}"/></clipPath>
        <clipPath id="icon"><rect x="#{LEFT}" y="#{top}" width="64" height="64" rx="15"/></clipPath>
      </defs>
      <rect width="100%" height="100%" fill="#{style[:background]}"/>
      #{outline}
      <g clip-path="url(#shot)"><g clip-path="url(#crop)">
        <image href="#{embed(picture[:screenshot])}" x="#{x - shot_x * scale}" y="#{y - shot_y * scale}" width="#{style[:size][0] * scale}" height="#{style[:size][1] * scale}"/>
      </g></g>
      <image href="#{embed(icon(name))}" x="#{LEFT}" y="#{top}" width="64" height="64" clip-path="url(#icon)"/>
      <text x="#{LEFT + 82}" y="#{top + 43}" font-size="32" font-weight="600" fill="#1b1b18">#{CGI.escapeHTML(title)}</text>
      #{headline.join("\n  ")}
      <text x="#{LEFT}" y="#{small}" font-size="26" font-weight="500" fill="#{style[:accent]}">#{CGI.escapeHTML(picture[:small])}</text>
    </svg>
  SVG
end

names = ARGV.empty? ? PICTURES.keys : ARGV
unknown = names - PICTURES.keys
abort "Unknown picture: #{unknown.join(", ")}. Known: #{PICTURES.keys.join(", ")}" unless unknown.empty?
["Inter", "Noto Sans CJK SC"].each do |font|
  abort "The font #{font} is not installed, see the top of this file" unless run("fc-list", font).include?(":")
end

names.each do |name|
  picture = PICTURES.fetch(name)
  page = File.join(ROOT, page_path(name))
  source = File.read(page)
  alt = CGI.unescapeHTML(source[/property="og:image:alt" content="([^"]*)"/, 1].to_s)
  title, headline = alt.split(/: |：/, 2)
  lines = picture[:lines].join(name.end_with?("-zh") ? "" : " ")
  abort "#{page_path(name)}: og:image:alt says #{headline.inspect}, the lines in this script say #{lines.inspect}" unless headline == lines

  style = STYLES.fetch(name.rpartition("-").first)
  screenshot = File.join(ROOT, "assets", picture[:screenshot])
  abort "assets/#{picture[:screenshot]} does not exist, change it in PICTURES" unless File.file?(screenshot)
  width, height = run("identify", "-format", "%w %h", screenshot).split.map(&:to_f)
  expected = style[:size]
  unless (width / height - expected[0].to_f / expected[1]).abs < 0.005
    abort "assets/#{picture[:screenshot]} is #{width.to_i}x#{height.to_i}, another shape than #{expected.join("x")}: change size and shot in STYLES"
  end

  file = File.join(ROOT, "assets/share/#{name}.jpg")
  Dir.mktmpdir do |directory|
    png = File.join(directory, "picture.png")
    File.binwrite(png, run("rsvg-convert", "--unlimited", input: svg(name, title, picture, style)))
    # The comment lets script/check_invariants.rb see which text and files a picture was drawn with.
    drawn = [alt, *[picture[:screenshot], icon(name)].map { |asset| "#{asset} #{Digest::SHA256.file(File.join(ROOT, "assets", asset)).hexdigest[0, 8]}" }]
    run("convert", png, "-strip", "-set", "comment", drawn.join("\n").gsub("%", "%%"), "-sampling-factor", "4:4:4", "-quality", "88", file)
  end

  # Sites that show previews keep a picture by its address, so a changed picture needs a new one.
  version = Digest::SHA256.file(file).hexdigest[0, 8]
  address = %r{(/assets/share/#{name}\.jpg\?v=)\h*}
  abort "#{page_path(name)}: no og:image with /assets/share/#{name}.jpg?v=" unless source.match?(address)
  File.write(page, source.sub(address) { "#{Regexp.last_match(1)}#{version}" })
  puts "assets/share/#{name}.jpg (#{File.size(file) / 1024} KB)"
end
