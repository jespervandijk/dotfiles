Install Packages Script

Install just and clone the dotfiles

```bash
curl --proto '=https' --tlsv1.2 -sSf https://just.systems/install.sh | bash -s -- --to ~/bin
export PATH="$HOME/bin:$PATH"
git clone https://github.com/jespervandijk/dotfiles.git ~/.local/share/chezmoi
```

Run script (a summary of failed steps is printed at the end)

```bash
cd ~/.local/share/chezmoi && just linux
```

Manual Actions

- Choose different rofi theme (one is set by chezmoi) -> https://github.com/newmanls/rofi-themes-collection
- Set rofi keyboard shortcut in mint keyboard shortcuts (command = rofi -show drun -show-icons)
