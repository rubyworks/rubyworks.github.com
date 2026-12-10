#!/usr/bin/env ruby
# Builds index.html, 404.html and qr/*.svg from gems.yml.
#
#   ruby build.rb
#
# Needs the `qrencode` program for the QR codes. The icons on the cards
# are read from assets/.

require "yaml"
require "cgi"
require "fileutils"

ROOT   = __dir__
GROUPS = YAML.load_file(File.join(ROOT, "gems.yml"))
INK    = "1d1823"

def h(text)
  CGI.escapeHTML(text)
end

# Escapes a description and turns `backticked` spans into <code>.
def prose(text)
  h(text).gsub(/`([^`]+)`/) { "<code>#{$1}</code>" }
end

def repo(name)
  "https://github.com/rubyworks/#{name}"
end

# The project's own site, or nil when gems.yml says `home: false`.
def home(name, entry)
  "https://rubyworks.github.io/#{name}/" unless entry["home"] == false
end

# Reads an icon from assets/ for use inline, so it takes the link's colour.
def icon(path)
  svg   = File.read(File.join(ROOT, "assets", path))
  box   = svg[/viewBox="([^"]+)"/, 1]
  inner = svg[/<svg[^>]*>(.*)<\/svg>/m, 1].gsub(/\s+/, " ").gsub(/ fill="#[0-9a-fA-F]+"/, "").strip
  %(<svg viewBox="#{box}" fill="currentColor" aria-hidden="true">#{inner}</svg>)
end

ICONS = {
  home:     icon("home.svg"),
  github:   icon("github.svg"),
  rubygems: icon("rubygems/rubygems_logo.svg")
}

def qr(name, url)
  file = File.join(ROOT, "qr", "#{name}.svg")
  ok = system("qrencode", "-t", "SVG", "--svg-path", "-l", "L", "-m", "0", "-s", "4",
              "--foreground=#{INK}", "--background=ffffff", "-o", file, url)
  abort "qrencode failed for #{name}" unless ok
end

STYLE = <<~CSS
  @font-face {
    font-family: "Schibsted Grotesk";
    src: url("/fonts/schibsted-grotesk.woff2") format("woff2");
    font-weight: 400 900;
    font-display: swap;
  }

  :root {
    --ground: #f3f2f7;
    --card: #ffffff;
    --edge: #dfdce7;
    --ink: #1d1823;
    --quiet: #5d566b;
    --ruby: #b0123f;
    --chip: #f1eff6;
  }

  * { box-sizing: border-box; }

  html {
    background: var(--ground);
    color: var(--ink);
    font-family: "Schibsted Grotesk", "Helvetica Neue", Arial, sans-serif;
    line-height: 1.5;
    -webkit-text-size-adjust: 100%;
  }

  body {
    margin: 0 auto;
    max-width: 84rem;
    padding: 0 1.25rem;
    text-align: center;
  }

  a { color: var(--ruby); text-underline-offset: 0.18em; }
  a:focus-visible, code[tabindex]:focus-visible {
    outline: 2px solid var(--ruby);
    outline-offset: 3px;
    border-radius: 3px;
  }

  code {
    font-family: ui-monospace, "SF Mono", Menlo, Consolas, monospace;
    font-size: 0.875em;
  }

  header { padding: clamp(3rem, 8vw, 6rem) 0 clamp(1.5rem, 4vw, 3rem); }

  .mark { width: 3.5rem; height: 3.5rem; }

  h1 {
    margin: 0.75rem 0 0;
    font-size: clamp(2.75rem, 8vw, 4.75rem);
    font-weight: 800;
    line-height: 1;
    letter-spacing: -0.035em;
  }

  .about {
    max-width: 32em;
    margin: 1.25rem auto 0;
    font-size: 1.2rem;
    color: var(--quiet);
  }

  section { padding: clamp(1.75rem, 4vw, 3rem) 0; }

  h2 {
    margin: 0;
    font-size: 1.5rem;
    font-weight: 700;
    letter-spacing: -0.015em;
  }

  .blurb { margin: 0.25rem 0 0; color: var(--quiet); }

  .cards {
    display: flex;
    flex-wrap: wrap;
    justify-content: center;
    gap: 1.25rem;
    margin: 1.75rem 0 0;
    padding: 0;
    list-style: none;
  }

  .card {
    display: flex;
    flex-direction: column;
    flex: 0 1 19rem;
    padding: 1.25rem;
    background: var(--card);
    border: 1px solid var(--edge);
    border-radius: 10px;
    text-align: left;
  }

  .top {
    display: flex;
    gap: 1rem;
    align-items: flex-start;
    justify-content: space-between;
    flex: 1;
  }

  h3 {
    margin: 0;
    font-size: 1.35rem;
    font-weight: 700;
    line-height: 1.2;
    letter-spacing: -0.015em;
    overflow-wrap: anywhere;
  }

  h3 a { color: var(--ink); text-decoration: none; }
  h3 a:hover { color: var(--ruby); text-decoration: underline; }

  .card p { margin: 0.4rem 0 0; color: var(--quiet); font-size: 0.95rem; }
  .card p code { color: var(--ink); }

  .qr { flex: none; display: block; line-height: 0; }
  .qr img { display: block; width: 4.25rem; height: 4.25rem; }

  .install {
    display: block;
    margin: 1rem 0 0;
    padding: 0.5rem 0.7rem;
    background: var(--chip);
    border-radius: 6px;
    color: var(--ink);
    white-space: nowrap;
    overflow-x: auto;
    user-select: all;
  }

  .card .links { display: flex; gap: 0.9rem; margin: 0.9rem 0 0; }
  .links a { display: block; color: var(--quiet); line-height: 0; }
  .links a:hover { color: var(--ruby); }
  .links svg { display: block; width: 1.4rem; height: 1.4rem; }
  .links a:last-child svg { width: 1.8rem; height: 1.8rem; margin: -0.2rem; }

  footer {
    padding: 2rem 0 4rem;
    color: var(--quiet);
    font-size: 0.9rem;
  }

  footer p { max-width: 40em; margin: 0 auto 0.5rem; }
CSS

MARK = <<~SVG.strip
  <svg class="mark" viewBox="0 0 32 32" aria-hidden="true"><path d="M9 4h14l7 8-14 17L2 12z" fill="#b0123f"/><path d="M9 4l7 8 7-8M2 12h28M16 12v17" stroke="#f3f2f7" stroke-width="1.4" fill="none"/></svg>
SVG

ICON = "data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 32 32'%3E" \
       "%3Cpath d='M9 4h14l7 8-14 17L2 12z' fill='%23b0123f'/%3E" \
       "%3Cpath d='M9 4l7 8 7-8M2 12h28M16 12v17' stroke='%23f3f2f7' stroke-width='1.4' fill='none'/%3E%3C/svg%3E"

def page(title, body)
  <<~HTML
    <!DOCTYPE html>
    <html lang="en">
    <head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>#{h(title)}</title>
    <meta name="description" content="Open-source Ruby gems: Facets, ANSI, Hashery, QED, Rubytest and more.">
    <link rel="icon" href="#{ICON}">
    <style>
    #{STYLE.strip}
    </style>
    </head>
    <body>

    #{body.strip}

    </body>
    </html>
  HTML
end

def link(url, kind, label)
  %(<a href="#{url}" title="#{h(label)}" aria-label="#{h(label)}">#{ICONS[kind]}</a>)
end

def card(name, entry)
  title = entry["title"] || name.capitalize
  site  = home(name, entry)
  main  = site || repo(name)
  where = site ? "home page" : "GitHub repository"
  links = []
  links << link(site, :home, "#{title} home page") if site
  links << link(repo(name), :github, "#{title} on GitHub")
  links << link("https://rubygems.org/gems/#{name}", :rubygems, "#{title} on RubyGems")
  <<~HTML
    <li class="card">
      <div class="top">
        <div>
          <h3><a href="#{main}">#{h(title)}</a></h3>
          <p>#{prose(entry["about"])}</p>
        </div>
        <a class="qr" href="#{main}" title="#{h(title)} #{where}"><img src="/qr/#{name}.svg" width="68" height="68" alt="QR code for the #{h(title)} #{where}" loading="lazy"></a>
      </div>
      <code class="install" tabindex="0">gem install #{h(name)}</code>
      <p class="links">#{links.join}</p>
    </li>
  HTML
end

count = GROUPS.sum { |g| g["gems"].size }

FileUtils.rm_rf(File.join(ROOT, "qr"))
FileUtils.mkdir_p(File.join(ROOT, "qr"))

sections = GROUPS.map do |group|
  cards = group["gems"].map do |name, entry|
    entry = { "about" => entry } if entry.is_a?(String)
    qr(name, home(name, entry) || repo(name))
    card(name, entry)
  end
  <<~HTML
    <section>
      <h2>#{h(group["group"])}</h2>
      <p class="blurb">#{h(group["about"])}</p>
      <ul class="cards">
    #{cards.join.gsub(/^/, "    ").rstrip}
      </ul>
    </section>
  HTML
end

index = page("Rubyworks", <<~HTML)
  <header>
    #{MARK}
    <h1>Rubyworks</h1>
    <p class="about">Open-source Ruby gems by Thomas Sawyer and contributors. Some were first written for Ruby 1.8, and all are still maintained.</p>
  </header>

  <main>

  #{sections.join("\n").strip}

  </main>

  <footer>
    <p>All source is at <a href="https://github.com/rubyworks">github.com/rubyworks</a>, and every gem is on <a href="https://rubygems.org/profiles/transami">RubyGems</a>.</p>
    <p>Retired projects, Turn and Smeagol among them, are kept read-only at <a href="https://github.com/rubyunworks">github.com/rubyunworks</a>.</p>
    <p>The blog that lived here from 2008 to 2011 is in <a href="https://github.com/rubyworks/rubyworks.github.io/commits/master">this site's history</a>.</p>
  </footer>
HTML

missing = page("Page not found | Rubyworks", <<~HTML)
  <header>
    #{MARK}
    <h1>Rubyworks</h1>
    <p class="about">This page is gone. The site is now a single page of gems; the blog and project pages that were here until 2011 are in the site's history.</p>
    <p class="about"><a href="/">See the gems</a></p>
  </header>
HTML

File.write(File.join(ROOT, "index.html"), index)
File.write(File.join(ROOT, "404.html"), missing)
puts "Built index.html with #{count} gems."
