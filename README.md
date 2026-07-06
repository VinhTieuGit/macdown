# MacDown

This is a fork of [MacDownApp/macdown](https://github.com/MacDownApp/macdown), the open source Markdown editor for macOS created by [@uranusjr](https://github.com/uranusjr) and released under the MIT License. This fork adds a live terminal pane inside the editor. (Just want vanilla MacDown, no terminal? [Get it here](http://macdown.uranusjr.com/download/latest/).)

![terminal pane in action](Readme_pic.png)

## Features added in this fork

* **⌘⌥T** toggles a real PTY shell session in a resizable bottom split pane, backed by [SwiftTerm](https://github.com/migueldeicaza/SwiftTerm).
* **⌘Return** with the cursor inside a &#96;&#96;&#96;bash/sh/zsh/shell&#96;&#96;&#96; fenced code block runs that block's contents directly in the terminal (auto-opens the pane if it's closed).
* Bundled MesloLGS NF font + a Paper/Dark theme picker for the terminal, in Preferences.

Proposed upstream as [MacDownApp/macdown#1378](https://github.com/MacDownApp/macdown/issues/1378); until/unless merged, this feature only exists on this fork.

## Install

No packaged release exists yet for this fork — build from source.

### Requirements

* OS X SDK (10.14 or later)
* Git
* [Bundler](http://bundler.io)

> Note: Old versions of CocoaPods are not supported. Please use Bundler to execute CocoaPods, or make sure your CocoaPods is later than shown in `Gemfile.lock`.

> Note: The Command Line Tools (CLT) should be unnecessary. If you failed to compile without it, please install CLT with
>
>     xcode-select --install

An appropriate SDK should be bundled with Xcode 5 or later versions.

### Build steps

    git clone https://github.com/VinhTieuGit/macdown.git
    cd macdown
    git checkout feature/terminal-pane
    git submodule update --init
    bundle install
    bundle exec pod install
    make -C Dependency/peg-markdown-highlight

Then open `MacDown.xcworkspace` in Xcode. If you run into build issues later on, try updating dependencies:

    git submodule update
    bundle exec pod install

## License

MacDown is released under the terms of MIT License. You may find the content of the license [here](http://opensource.org/licenses/MIT), or inside the `LICENSE` directory.

You may find full text of licenses about third-party components in the `LICENSE` directory, or the **About MacDown** panel in the application.

The following editor themes and CSS files are extracted from [Mou](http://mouapp.com), courtesy of Chen Luo:

* Mou Fresh Air
* Mou Fresh Air+
* Mou Night
* Mou Night+
* Mou Paper
* Mou Paper+
* Tomorrow
* Tomorrow Blue
* Tomorrow+
* Writer
* Writer+
* Clearness
* Clearness Dark
* GitHub
* GitHub2
