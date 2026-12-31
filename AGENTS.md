# AGENTS.md

zhxl.me 的源码，GitHub Pages 用默认的 Jekyll 设置构建。合并到 main 就会上线。

## 语言

- 默认是英文，中文加上路径以后才出现：英文在 `/`、`/dawnary/`，中文在 `/zh/`、`/zh/dawnary/`。
- 新页面同时做英文和中文两版，并用 hreflang 互相标注，`x-default` 指向英文。
- 只有英文版的页面列在 `script/check_invariants.rb` 的 `ENGLISH_ONLY`，加入前先由用户确认。
- 根目录的 `名称-语言.html` 和 `名称-语言.md` 是应用文档，语言写在文件名里。`.md` 文档的 hreflang 由 `_layouts/default.html` 按现有文件生成；增加新语言时，布局和脚本里的语言表要一起改。
- 英文站名是 Adrift, at Peace，中文站名是飘荡与安宁。英文页面不放小红书等只面向中国用户的信息。`dawnary-membership-en.md` 和 `dawnary-share-en.md` 目前因分享活动提到小红书，要改先问用户。
- 语言切换链接用 `data-set-language`，地址里不带 `?lang=`。跳转逻辑在 `assets/language.js`，有两种语言的页面都要加载它。应用文档不加载，切换链接只标 `lang`。
- `/en/`、`/dawnary/en/`、`/filefacet/` 等旧地址只负责跳转，不放内容。

## 分享卡片和网站地图

- 应用主页（`/名称/`）带分享用的 `og:`、`twitter:` 标签和一张 1200×630 的图。图上的标题就是页面大标题。
- 改了应用名称、大标题、图标或截图后，运行 `ruby script/make_share_pictures.rb` 重画 `assets/share/` 里的图，它会同时更新页面里的图片地址。需要装的工具和字体写在脚本开头。
- 截图换了文件名时，先改脚本里 `PICTURES` 的 `screenshot`；换了长宽比时，先改 `STYLES` 的 `size` 和 `shot`。
- 改名称或大标题时，先改页面的 `og:image:alt` 和脚本里 `PICTURES` 的 `lines`（换行位置）。图上的小字（平台、是否免费）写在 `small`，检查脚本不核对它。
- 增删页面后运行 `ruby script/check_invariants.rb --write-sitemap`，更新 `sitemap.xml`。

## 搜索引擎

- 根目录的 `googlea51f87476eaa0e7b.html` 向 Google Search Console 证明网站归用户所有，`b16f8a129b3971ee352da9cc959a7363.txt` 是向 Bing 提交网址用的 IndexNow 密钥。两个文件都要一直保留，内容不能改。仓库是公开的，所以密钥别人也看得到；它只能用来提交本站的网址，可以接受。

## 验证

```bash
ruby script/check_invariants.rb
```

脚本只用 Ruby 标准库，逐条列出它检查的规则，有问题时返回非零。它不检查外部链接，也不检查文案。规则有变化时改脚本，不要绕过它。

改了外观的页面，两种语言、浅色和深色、电脑和手机宽度都要看一遍。

## 发布

- 每个改动开一个 PR。用户看过并同意后才合并。
- 不需要发布到网站的文件要加进 `_config.yml` 的 `exclude`，否则会被当成网页公开。
