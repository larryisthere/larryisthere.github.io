#!/usr/bin/env ruby
# frozen_string_literal: true

# Site rules locked as executable checks: language versions, internal links, share cards and sitemap.
# Run: ruby script/check_invariants.rb [site directory]
# After adding or removing a page: ruby script/check_invariants.rb --write-sitemap

require "cgi"
require "digest"
require "yaml"

Encoding.default_external = Encoding::UTF_8
Encoding.default_internal = Encoding::UTF_8

WRITE_SITEMAP = !ARGV.delete("--write-sitemap").nil?
ROOT = File.expand_path(ARGV[0] || File.join(__dir__, ".."))
SITE = "https://zhxl.me"

# File name suffix of an app document => language tag. _layouts/default.html holds the same list.
LANGUAGES = { "en" => "en", "zh" => "zh-CN", "zh-tw" => "zh-TW", "ja" => "ja", "ko" => "ko" }.freeze

# Pages without a Chinese version. The user decides what goes here.
ENGLISH_ONLY = ["/support/", "/tagivy/compare/"].freeze

# Files in the repository that must not become pages; _config.yml has to exclude them.
NOT_PUBLISHED = ["AGENTS.md", "CLAUDE.md", "CNAME", "script"].freeze

# Notes shipped with third-party files, not pages of this site.
THIRD_PARTY = ["assets/remixicon/README.md"].freeze

# Files that prove to search engines who owns the site => exact content. Not pages; removing one ends the proof.
OWNERSHIP_FILES = {
  # Google Search Console
  "googlea51f87476eaa0e7b.html" => "google-site-verification: googlea51f87476eaa0e7b.html",
  # IndexNow, used by Bing
  "b16f8a129b3971ee352da9cc959a7363.txt" => "b16f8a129b3971ee352da9cc959a7363"
}.freeze

$failures = []

def check(fact)
  problems = Array(yield).compact
  if problems.empty?
    puts "ok   #{fact}"
  else
    puts "FAIL #{fact}"
    problems.each { |problem| puts "       #{problem}" }
    $failures << fact
  end
end

# One HTML or Markdown source file, with the address visitors open.
class Page
  Tag = Struct.new(:name, :attributes)

  attr_reader :path, :address, :source

  def initialize(path)
    @path = path
    @address = "/#{path.sub(/(\A|\/)index\.html\z/, '\1').sub(/\.md\z/, ".html")}"
    @source = File.read(File.join(ROOT, path)).gsub(/<!--.*?-->/m, "")
  end

  def markdown?
    path.end_with?(".md")
  end

  def tags
    @tags ||= source.gsub(%r{(<(script|style)\b[^>]*>).*?</\2>}mi, '\1').scan(/<([a-z][a-z0-9]*)\b((?:"[^"]*"|'[^']*'|[^>"'])*)>/mi).map do |name, rest|
      attributes = rest.scan(/([^\s=\/"']+)(?:\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s"'>]+)))?/m)
      Tag.new(name.downcase, attributes.map { |key, *values| [key.downcase, CGI.unescapeHTML(values.compact.first.to_s)] }.to_h)
    end
  end

  def all(name, attribute = nil)
    tags.select { |tag| tag.name == name && (attribute.nil? || tag.attributes.key?(attribute)) }
  end

  def canonical
    tag = all("link").find { |link| link.attributes["rel"] == "canonical" }
    tag && tag.attributes["href"]
  end

  # [[language tag, address], ...] as written, so duplicates stay visible.
  def alternates
    all("link", "hreflang").select { |link| link.attributes["rel"].to_s.casecmp?("alternate") }.map { |link| [link.attributes["hreflang"], link.attributes["href"]] }
  end

  def refresh_target
    tag = all("meta").find { |meta| meta.attributes["http-equiv"].to_s.casecmp?("refresh") }
    tag && tag.attributes["content"].to_s[/url=(.*)\z/i, 1].to_s
  end

  def redirect?
    !refresh_target.nil?
  end

  # Values of a <meta property="..."> or <meta name="..."> tag.
  def meta(key)
    all("meta").select { |tag| [tag.attributes["property"], tag.attributes["name"]].include?(key) }.map { |tag| tag.attributes["content"] }
  end

  # Text the page shows inside the first element that matches.
  def text(pattern)
    CGI.unescapeHTML(source[pattern, 1].to_s.gsub(/<[^>]*>/, "")).strip
  end

  # App documents carry their language in the file name: assetly-privacy-en.html.
  def document
    match = path.match(/\A([^\/]+?)-(#{LANGUAGES.keys.sort_by { |key| -key.length }.join("|")})\.(?:html|md)\z/)
    match && [match[1], match[2]]
  end

  def language
    return LANGUAGES.fetch(document.last) if document
    address.start_with?("/zh/") ? "zh-CN" : "en"
  end

  # Address without the language, shared by all versions of a page.
  def subject
    document ? document.first : address.sub(%r{\A/zh/}, "/")
  end

  def ids
    @ids ||= tags.map { |tag| tag.attributes["id"] }.compact
  end

  # [tag, target] for everything the page points at.
  def links
    found = tags.flat_map do |tag|
      %w[href src poster].map { |key| [tag, tag.attributes[key]] if tag.attributes.key?(key) }.compact +
        tag.attributes["srcset"].to_s.split(",").map { |candidate| [tag, candidate.strip.split(/\s+/).first.to_s] }
    end
    found << [nil, refresh_target] if redirect?
    found += source.scan(/\]\(\s*<?([^)\s>]+)/).flatten.map { |target| [nil, target] } if markdown?
    found
  end
end

# Matched the way Jekyll does: as a glob or as the start of the path.
def excluded_paths
  config = File.join(ROOT, "_config.yml")
  File.exist?(config) ? Array((YAML.safe_load(File.read(config)) || {})["exclude"]) : []
end

EXCLUDED = excluded_paths.freeze

def published_files
  Dir.chdir(ROOT) { Dir.glob("**/*").select { |path| File.file?(path) } }
     .reject { |path| path.start_with?("_") || EXCLUDED.any? { |excluded| File.fnmatch?(excluded, path) || path.start_with?(excluded) } }.sort
end

FILES = published_files.freeze
PAGES = FILES.select { |path| path.end_with?(".html", ".md") && !THIRD_PARTY.include?(path) && !OWNERSHIP_FILES.key?(path) }.map { |path| Page.new(path) }.freeze
REDIRECTS, OTHERS = PAGES.partition(&:redirect?)
CONTENT = OTHERS.reject { |page| page.path == "404.html" }.freeze
BY_ADDRESS = PAGES.map { |page| [page.address, page] }.to_h.freeze
VERSIONS = CONTENT.group_by(&:subject).freeze
PUBLIC_ADDRESSES = (FILES.map { |path| "/#{path}" } + BY_ADDRESS.keys).freeze

# Address on this site that a link opens, without query and fragment. nil for other sites.
def internal_address(page_address, target)
  target = target.sub(/\A#{Regexp.escape(SITE)}(?=[\/?#]|\z)/, "")
  return nil if target.match?(/\A(?:[a-z][a-z0-9+.-]*:|\/\/)/i)
  path = target.sub(/[?#].*\z/m, "")
  return target.empty? || target.match?(/\A[?#]/) ? page_address : "/" if path.empty?
  path = File.join(page_address[/\A.*\//], path) unless path.start_with?("/")
  clean = File.expand_path(CGI.unescape(path.gsub("+", "%2B")), "/")
  path.end_with?("/") && clean != "/" ? "#{clean}/" : clean
end

check("Every page has an English and a Chinese version, except the listed English-only pages") do
  problems = VERSIONS.flat_map do |subject, versions|
    missing = %w[en zh-CN] - versions.map(&:language)
    if ENGLISH_ONLY.include?(subject)
      missing == ["zh-CN"] ? [] : ["#{subject} is listed as English-only but its versions are #{versions.map(&:path).join(", ")}"]
    else
      missing.map { |language| "#{versions.first.path}: no #{language} version" }
    end
  end
  problems + (ENGLISH_ONLY - VERSIONS.keys).map { |address| "#{address} is listed as English-only but does not exist" }
end

check("Every page names all its language versions with hreflang, and x-default is English") do
  CONTENT.reject(&:markdown?).flat_map do |page|
    versions = VERSIONS.fetch(page.subject)
    expected = versions.size == 1 ? [] : versions.map { |version| [version.language, SITE + version.address] }
    english = versions.find { |version| version.language == "en" }
    expected += [["x-default", SITE + english.address]] if english && versions.size > 1
    (expected - page.alternates).map { |language, address| "#{page.path}: missing hreflang #{language} #{address}" } +
      (page.alternates - expected).map { |language, address| "#{page.path}: unexpected hreflang #{language} #{address}" } +
      page.alternates.group_by(&:first).select { |_, list| list.uniq.size < list.size }.keys.map { |language| "#{page.path}: hreflang #{language} appears twice" }
  end
end

# Markdown documents get their hreflang from the layout when GitHub builds the site.
check("The document layout writes hreflang for the same languages this script knows") do
  layout = File.read(File.join(ROOT, "_layouts/default.html"))
  listed = layout[/assign languages = "([^"]*)"/, 1].to_s.split(",").map { |entry| entry.split("=") }
  problems = []
  problems << "layout lists #{listed.to_h}, script lists #{LANGUAGES}" unless listed.to_h == LANGUAGES && listed.size == LANGUAGES.size
  problems << "layout writes no hreflang per language" unless layout.include?('hreflang="{{ code }}"')
  problems << "layout writes no x-default" unless layout.include?('hreflang="x-default"')
  problems + CONTENT.select { |page| page.markdown? && page.document.nil? }.map do |page|
    "#{page.path}: would be published; name it NAME-LANGUAGE.md in the top directory or exclude it in _config.yml"
  end
end

check("The html lang attribute matches the page's address") do
  (CONTENT + REDIRECTS).reject(&:markdown?).map do |page|
    lang = page.all("html").map { |tag| tag.attributes["lang"] }
    "#{page.path}: lang is #{lang.join(", ")}, expected #{page.language}" unless lang == [page.language]
  end
end

check("Canonical links point at the page itself") do
  CONTENT.reject(&:markdown?).map do |page|
    next if page.canonical.nil? && page.document
    "#{page.path}: canonical is #{page.canonical.inspect}, expected #{SITE + page.address}" unless page.canonical == SITE + page.address
  end
end

check("Pages in both languages load language.js with their own address and language, and offer the other language") do
  CONTENT.flat_map do |page|
    bilingual = page.document.nil? && VERSIONS.fetch(page.subject).size > 1
    script = page.all("script").find { |tag| tag.attributes["src"].to_s.start_with?("/assets/language.js") }
    switches = page.all("a", "data-set-language").map { |tag| [tag.attributes["data-set-language"], tag.attributes["href"]] }
    if script.nil?
      next bilingual ? ["#{page.path}: does not load language.js"] : switches.map { "#{page.path}: data-set-language without language.js" }
    end
    current, other = page.language == "en" ? %w[en zh] : %w[zh en]
    plain = page.subject.delete_prefix("/").delete_suffix("/")
    destination = other == "zh" ? "/zh#{page.subject}" : page.subject
    problems = []
    problems << "data-page is #{script.attributes["data-page"].inspect}, expected #{plain.inspect}" unless script.attributes["data-page"] == plain
    problems << "data-current-language is #{script.attributes["data-current-language"].inspect}, expected #{current.inspect}" unless script.attributes["data-current-language"] == current
    problems << "language switch is #{switches.inspect}, expected #{[[other, destination]].inspect}" unless switches.uniq == [[other, destination]]
    problems.map { |problem| "#{page.path}: #{problem}" }
  end
end

check("Links stay in the page's language, except marked language switches, and carry no ?lang=") do
  PAGES.flat_map do |page|
    page.links.map do |tag, target|
      next "#{page.path}: #{target} carries ?lang=" if internal_address(page.address, target) && target.match?(/[?&]lang=/)
      next if page.redirect? || (tag && (tag.name != "a" || tag.attributes.key?("lang")))
      linked = BY_ADDRESS[internal_address(page.address, target)]
      next if linked.nil? || linked.redirect? || linked.language == page.language
      # Plain Markdown links have no lang attribute, so links between a document's own versions are allowed.
      next if page.markdown? && linked.subject == page.subject
      # A document in a third language may link to the English or Chinese page.
      same = (VERSIONS[linked.subject] || []).find { |version| version.language == page.language }
      "#{page.path}: #{target} is #{linked.language}, use #{same.address}" if same
    end
  end
end

check("Old addresses only redirect, straight to an existing page") do
  REDIRECTS.flat_map do |page|
    target = internal_address(page.address, page.refresh_target)
    destination = BY_ADDRESS[target]
    problems = []
    problems << "redirects to #{page.refresh_target}, which is not a content page" if destination.nil? || destination.redirect?
    problems << "canonical is #{page.canonical.inspect}, expected #{SITE}#{target}" unless page.canonical == "#{SITE}#{target}"
    problems << "a redirect needs no hreflang" unless page.alternates.empty?
    problems << "missing noindex" unless page.all("meta").any? { |meta| meta.attributes["name"] == "robots" && meta.attributes["content"].to_s.include?("noindex") }
    problems.map { |problem| "#{page.path}: #{problem}" }
  end
end

check("Internal links and assets exist") do
  from_pages = PAGES.flat_map do |page|
    page.links.map do |_, target|
      address = internal_address(page.address, target)
      next if address.nil?
      # GitHub Pages also serves /name for /name.html, but links use the full address.
      next "#{page.path}: #{target} does not exist" unless PUBLIC_ADDRESSES.include?(address)
      fragment = target[/#(.+)\z/, 1]
      linked = BY_ADDRESS[address]
      next if fragment.nil? || fragment == "top" || linked.nil? || linked.markdown?
      "#{page.path}: #{target} points at a missing id" unless linked.ids.include?(CGI.unescape(fragment))
    end
  end
  from_styles = FILES.select { |path| path.end_with?(".css") }.flat_map do |path|
    File.read(File.join(ROOT, path)).scan(/url\(\s*["']?([^"')]+)/).flatten.map do |target|
      address = internal_address("/#{path}", target)
      "#{path}: #{target} does not exist" if address && !PUBLIC_ADDRESSES.include?(address)
    end
  end
  from_pages + from_styles
end

# [width, height, comment] of a JPEG file. script/make_share_pictures.rb puts the text and files it used in the comment.
def jpeg(path)
  data = File.binread(path)
  size = comment = nil
  position = 2
  while data[position]&.ord == 0xFF && (marker = data[position + 1]&.ord) && marker != 0xDA
    length = data[position + 2, 2].unpack1("n")
    body = data[position + 4, length - 2]
    size = body.unpack("xnn").reverse if (0xC0..0xCF).cover?(marker) && ![0xC4, 0xC8, 0xCC].include?(marker)
    comment = body.dup.force_encoding(Encoding::UTF_8) if marker == 0xFE
    position += 2 + length
  end
  [*(size || [nil, nil]), comment]
end

# An app's own page is /NAME/ and opens with the app's icon and name.
PRODUCTS = VERSIONS.select { |subject, versions| subject.match?(%r{\A/[^/]+/\z}) && versions.any? { |page| page.source.include?('class="product-identity"') } }.freeze

check("Product pages have a share card that matches the page and its picture") do
  PRODUCTS.flat_map do |subject, versions|
    versions.flat_map do |page|
      chinese = page.language == "zh-CN"
      name = page.text(%r{class="product-identity">.*?<span>(.*?)</span>}m)
      headline = page.text(%r{<h1\b[^>]*>(.*?)</h1>}m)
      picture = "assets/share/#{subject.delete("/")}-#{chinese ? "zh" : "en"}.jpg"
      file = File.join(ROOT, picture)
      next "#{page.path}: #{picture} does not exist, run script/make_share_pictures.rb" unless File.file?(file)
      width, height, comment = jpeg(file)
      drawn, *used = comment.to_s.split("\n")
      alt = "#{name}#{chinese ? "：" : ": "}#{headline}"
      expected = {
        "og:type" => "website",
        "og:site_name" => chinese ? "飘荡与安宁" : "Adrift, at Peace",
        "og:locale" => chinese ? "zh_CN" : "en_US",
        "og:locale:alternate" => chinese ? "en_US" : "zh_CN",
        "og:url" => page.canonical,
        "og:description" => page.meta("description").first,
        # The end of the address changes with the picture, because previews are kept by address.
        "og:image" => "#{SITE}/#{picture}?v=#{Digest::SHA256.file(file).hexdigest[0, 8]}",
        "og:image:type" => "image/jpeg",
        "og:image:width" => width.to_s,
        "og:image:height" => height.to_s,
        "og:image:alt" => alt,
        "twitter:card" => "summary_large_image"
      }
      problems = expected.reject { |key, value| page.meta(key) == [value] }.map { |key, value| "#{key} is #{page.meta(key).inspect}, expected #{value.inspect}" }
      titles = page.meta("og:title")
      problems << "og:title is #{titles.inspect}, expected one that starts with #{name}" unless titles.size == 1 && titles.first.start_with?(name)
      problems << "#{picture} is #{width}x#{height}, expected 1200x630" unless [width, height] == [1200, 630]
      problems << "#{picture} was drawn with #{drawn.inspect}, run script/make_share_pictures.rb" unless drawn == alt
      problems += used.map(&:split).reject { |asset, hash| File.file?(File.join(ROOT, "assets", asset)) && Digest::SHA256.file(File.join(ROOT, "assets", asset)).hexdigest.start_with?(hash) }
                      .map { |asset, _| "#{picture} shows an older assets/#{asset}, run script/make_share_pictures.rb" }
      problems += used.map { |line| line.split.first }.reject { |asset| page.links.any? { |_, target| target == "/assets/#{asset}" } }
                      .map { |asset| "#{picture} shows assets/#{asset}, which the page does not use, change it in script/make_share_pictures.rb" }
      problems << "#{picture} does not say which files it was drawn with, run script/make_share_pictures.rb" if used.empty?
      problems.map { |problem| "#{page.path}: #{problem}" }
    end
  end
end

# Every page for search engines; old addresses and the not-found page stay out.
SITEMAP = <<~XML
  <?xml version="1.0" encoding="UTF-8"?>
  <urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
  #{CONTENT.map { |page| "  <url><loc>#{SITE}#{page.address}</loc></url>" }.sort.join("\n")}
  </urlset>
XML
File.write(File.join(ROOT, "sitemap.xml"), SITEMAP) if WRITE_SITEMAP

check("sitemap.xml lists every page, and robots.txt points at it") do
  read = ->(name) { File.file?(File.join(ROOT, name)) ? File.read(File.join(ROOT, name)) : "" }
  problems = []
  problems << "sitemap.xml is out of date, run script/check_invariants.rb --write-sitemap" unless read.call("sitemap.xml") == SITEMAP
  problems << "robots.txt has no line Sitemap: #{SITE}/sitemap.xml" unless read.call("robots.txt").lines(chomp: true).include?("Sitemap: #{SITE}/sitemap.xml")
  problems
end

check("Search engine ownership files are published unchanged") do
  OWNERSHIP_FILES.map do |path, content|
    next "#{path} does not exist or is excluded in _config.yml" unless FILES.include?(path)
    "#{path} does not contain exactly #{content.inspect}" unless File.read(File.join(ROOT, path)).strip == content
  end
end

check("Files for tools and contributors are not published") do
  (NOT_PUBLISHED - EXCLUDED.map { |path| path.chomp("/") }).map { |path| "_config.yml does not exclude #{path}" }
end

puts "\n#{CONTENT.size} pages, #{REDIRECTS.size} redirects."
if $failures.empty?
  puts "All site rules hold."
else
  puts "#{$failures.size} rule(s) failed."
  exit 1
end
