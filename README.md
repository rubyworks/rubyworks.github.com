# rubyworks.github.io

The front page of [Rubyworks](https://rubyworks.github.io/): one page
with a card for each live gem. GitHub Pages serves the `master` branch
as it is.

## Changing the list

The gems and their descriptions are in `gems.yml`. After editing it,
rebuild the page and the QR codes:

    ruby build.rb

This writes `index.html`, `404.html` and `qr/*.svg`; commit them along
with `gems.yml`. It needs the `qrencode` program. The page's layout and
styles are in `build.rb`, and the icons on the cards are read from
`assets/`.

Each card links to the project's home page (`rubyworks.github.io/NAME/`),
its GitHub repository and its RubyGems page, and its QR code points to
the home page. A gem with no home page has `home: false` in `gems.yml`;
its QR code points to GitHub instead.

## Credits

The typeface is [Schibsted Grotesk](https://github.com/schibsted/schibsted-grotesk),
served from `fonts/` under the SIL Open Font License (`fonts/OFL.txt`).

The Brite-built blog that was here from 2008 to 2011 is in this
repository's history, up to commit `ad88e00`.
