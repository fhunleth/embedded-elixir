# Embedded Elixir blog

## Contributing

1. Get [hugo](http://gohugo.io/). See install instructions at [hugo
   installation](https://gohugo.io/getting-started/installing/)
1. Clone this repository with submodules:

   ```bash
   git clone --recurse-submodules https://github.com/fhunleth/embedded-elixir.git
   ```

   Or if you already cloned it:

   ```bash
   git submodule update --init --recursive
   ```

1. Run `make post` to create a new blog entry
1. Run `make serve` to run a local server to see how it looks
1. Install [dprint](https://dprint.dev/) with `brew install dprint`, then run
   `make format` to format Markdown posts. For Hugo-specific blocks that need
   exact spacing, such as multiline shortcodes, wrap the block in
   `<!-- dprint-ignore-start -->` and `<!-- dprint-ignore-end -->`
1. Send a PR
1. When it gets merged to main, it will be on the embedded-elixir.com website
