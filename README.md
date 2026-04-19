# ShellExplorer v2.0

A modern terminal-based file manager that brings Windows "This PC" style navigation to the command line. Built entirely in Bash with full keyboard control, visual file hierarchy, and intuitive workflows.

---

## Overview

ShellExplorer is a terminal UI file manager designed for developers and system administrators who need efficient file navigation without leaving the shell. It provides a visual, hierarchical interface with sidebar navigation, real-time file filtering, and comprehensive file operations.

Key differentiators:
- Resizable terminal with atomic screen rendering (no flicker)
- Nerd Font icon support for visual file type identification
- Dual view modes: grid (compact) and list (detailed)
- Integrated clipboard with copy/cut/paste workflows
- Real-time search and advanced file filtering
- Disk usage visualization with color-coded warnings

---

## Features

### Navigation
- **Arrow keys / Vim keys** (hjkl) for browsing files and directories
- **Home key** jump to home directory
- **Backspace / B key** navigate to parent directory
- **Quick shortcuts** for common locations (This PC, Home, Desktop, etc.)
- **Address bar** for direct path input

### File Operations
- **Copy** files and directories (C key)
- **Cut** and **Paste** with visual clipboard indicator (X, V keys)
- **Delete** with confirmation dialogs (D key)
- **Rename** files and folders (R key)
- **Create** new files and directories (N key)
- **View properties** for size, permissions, and modification date (I key)

### View & Sort
- **Grid view** (3-column compact layout)
- **List view** (detailed with file information)
- **Sort options** by name, size, or modification date
- **Search/filter** files by name (/ key)
- **Content search** across file contents (? key)
- **Toggle hidden files** for visibility control (. key)

### UI Elements
- Color-coded file types with Nerd Font icons
- Terminal-aware responsive layout
- Header with current path and clipboard status
- Left sidebar with quick access shortcuts
- Footer with real-time disk usage and status messages
- Non-intrusive dialogs (Zenity or terminal-based)

---

## Requirements

### Essential
- **Bash 4.0+**
- **Unix-like system** (Linux, macOS, BSD, WSL)
- **JetBrainsMono Nerd Font** installed and configured in terminal

### Optional
- **Zenity** (for improved dialog boxes; fallback to terminal input if unavailable)

### Terminal Setup

1. Install JetBrainsMono Nerd Font:
   - Download from [nerd-fonts.com](https://www.nerdfonts.com)
   - Install in your system font directory
   
2. Configure your terminal to use JetBrainsMono Nerd Font:
   - GNOME Terminal: Edit → Preferences → Appearance
   - Konsole: Settings → Profiles → Appearance
   - iTerm2 (macOS): Preferences → Profiles → Text
   - VS Code: `"terminal.integrated.fontFamily": "JetBrainsMono Nerd Font"`

---

## Installation

### Quick Start

```bash
# Clone or download the repository
cd shell_explorer

# Make main script executable
chmod +x main.sh

# Run the application
./main.sh
```

### Add to PATH (Optional)

For system-wide access:

```bash
# Create symlink in /usr/local/bin or ~/bin
ln -s /path/to/shell_explorer/main.sh ~/.local/bin/se

# Now run from anywhere
se
```

---

## Usage

### Launching

```bash
./main.sh
```

The application opens with a full-screen terminal interface. Use the controls below to navigate and interact with files.

### Keyboard Controls

| Key | Action |
|-----|--------|
| **Navigation** | |
| **↑ / k** | Move up |
| **↓ / j** | Move down |
| **→ / Enter** | Open directory or file |
| **← / Backspace** | Go to parent directory |
| **Home** | Jump to home directory |
| **Tab** | Toggle grid/list view |
| **File Operations** | |
| **C** | Copy selected file |
| **X** | Cut selected file |
| **V** | Paste clipboard |
| **D** | Delete selected item |
| **R** | Rename selected item |
| **N** | Create new file/directory |
| **I** | View file properties |
| **View & Filter** | |
| **G** | Switch to grid view |
| **L** | Switch to list view |
| **S** | Cycle sort order (name → size → date) |
| **/** | Search files by name |
| **?** | Search file contents |
| **.** | Toggle hidden files |
| **Other** | |
| **A** | Activate address bar |
| **Esc** | Clear search filter |
| **Q** | Quit application |

---

## Architecture

### Module Organization

ShellExplorer is organized into modular components, each handling a specific domain:

```
shell_explorer/
├── main.sh              # Application entry point and event loop
└── lib/
    ├── colors.sh       # ANSI color definitions and text styles
    ├── state.sh        # Global application state and helpers
    ├── icons.sh        # Nerd Font icon mappings
    ├── nav.sh          # Navigation, sorting, filtering utilities
    ├── ui.sh           # Screen rendering and layout
    └── fileops.sh      # File operations (copy, delete, etc.)
```

### Design Patterns

**Modular Architecture**
Each library is independently sourced and focused on a single responsibility.

**Atomic Rendering**
All screen output is captured into a variable and printed atomically, preventing flicker during rapid redraws.

**State-Driven UI**
Global state variables (current directory, selection, sort order) drive all rendering decisions.

**Clipboard Abstraction**
Copy/cut/paste workflows use a unified clipboard model with operation type tracking.

**Terminal Introspection**
Real-time terminal size detection enables responsive layouts that adapt to window resizing.

---

## File Structure Breakdown

### main.sh
- **Purpose**: Application bootstrap and event loop
- **Responsibilities**:
  - Initialize all library modules
  - Set up signal handlers for clean exit
  - Implement keyboard input capture
  - Main event dispatch loop
  - Key binding definitions

### lib/colors.sh
- **Purpose**: Color and styling constants
- **Contents**:
  - ANSI foreground colors (8 colors)
  - ANSI background colors (theme-based)
  - Text styling (bold, dim, reset)
  - Named color variables for consistent theming

### lib/state.sh
- **Purpose**: Global application state
- **Contents**:
  - Current directory and selection tracking
  - Clipboard and operation mode
  - Search and view preferences
  - Terminal dimensions
  - Status message management
  - Helper functions (setstatus, clearstatus)

### lib/icons.sh
- **Purpose**: File type icon mappings
- **Contents**:
  - `get_icon()` - Returns icon for a given file type
  - Icon definitions for:
    - Special directories (Documents, Downloads, etc.)
    - Common file extensions (sh, py, pdf, etc.)
    - Symlinks and hidden files

### lib/nav.sh
- **Purpose**: Navigation and filtering utilities
- **Contents**:
  - `load_entries()` - Load and parse directory
  - `apply_filter()` - Search/filter implementation
  - `do_sort()` - Multi-key sort (name, size, date)
  - `nav_up()`, `nav_down()` - Selection movement
  - Terminal helpers (goto, pad, trunc, etc.)

### lib/ui.sh
- **Purpose**: Full-screen UI rendering
- **Contents**:
  - `draw_all()` - Main screen renderer
  - Header/sidebar/file list/footer layout
  - Disk usage visualization
  - Color-coded file type display
  - Responsive grid to terminal dimensions

### lib/fileops.sh
- **Purpose**: File operations and dialogs
- **Contents**:
  - `do_copy()`, `do_cut()`, `do_paste()` - Clipboard operations
  - `do_delete()`, `do_rename()`, `do_new()` - File management
  - `do_properties()` - File information display
  - `ask_input()`, `ask_confirm()` - User dialogs
  - Zenity integration with terminal fallback

---

## Performance Considerations

### Screen Rendering
- Output is buffered in a single variable and printed atomically to minimize flicker
- Terminal dimensions are recalculated only on screen redraws
- File lists are maintained in memory for fast navigation

### Directory Loading
- Directories are loaded with `ls` and cached in the ENTRIES array
- Filtering and sorting operate on cached entries
- Symlinks are preserved during operations for safety

### Dialog Boxes
- Uses Zenity for cleaner dialogs if available
- Falls back to terminal-based input without external dependencies

---

## Customization

### Terminal Font
Edit `lib/icons.sh` icon definitions to match your terminal font capabilities.

### Colors
Modify color variables in `lib/colors.sh` to customize the appearance:
```bash
BH="\e[48;5;17m"    # Header background
BN="\e[48;5;235m"   # Sidebar background
BP="\e[48;5;233m"   # File panel background
```

### Layout
Adjust sidebar width in `lib/state.sh`:
```bash
NAV_W=22  # Left sidebar width in columns
```

---

## Limitations & Future Work

### Current Limitations
- No multi-selection support
- Single clipboard (no history)
- Limited file preview capabilities
- No network filesystem support

### Planned Enhancements
- Multi-file selection with Shift/Ctrl
- Clipboard history and browser
- Text file preview pane
- Drag-and-drop alternative workflows
- Bookmarks and favorites system
- Custom file type associations

---

## Troubleshooting

### Icons appear as boxes or wrong characters
**Solution**: Ensure JetBrainsMono Nerd Font is installed and selected in your terminal.

### Screen doesn't redraw properly
**Solution**: Resize your terminal window or run `tput reset` to reinitialize terminal state.

### Dialogs not appearing
**Solution**: Install Zenity (`apt install zenity`) or use terminal-based dialogs. Check `ZENITY_OK` variable.

### Permissions denied on file operations
**Solution**: Ensure you have appropriate permissions. ShellExplorer respects system permissions.

---

## Contributing

To extend ShellExplorer:

1. Add new functions to appropriate library files
2. Maintain consistent naming conventions (action verbs: do_*, go_*, nav_*)
3. Update keybindings in main.sh event loop
4. Test thoroughly in the main event loop context
5. Document new features in this README

---

## License

This project is provided as-is for educational and personal use.

---

## Support

For issues, improvements, or questions:
- Review existing code comments in each module
- Check library file headers for function documentation
- Test in a clean terminal before reporting issues

---

**ShellExplorer v2.0** - Bringing graphical file management to the terminal.
