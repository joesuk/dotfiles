if ! filereadable(system('echo -n "${XDG_CONFIG_HOME:-$HOME/.config}/nvim/autoload/plug.vim"'))
	echo "Downloading junegunn/vim-plug to manage plugins..."
	silent !mkdir -p ${XDG_CONFIG_HOME:-$HOME/.config}/nvim/autoload/
	silent !curl "https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim" > ${XDG_CONFIG_HOME:-$HOME/.config}/nvim/autoload/plug.vim
	autocmd VimEnter * PlugInstall
endif

call plug#begin(system('echo -n "${XDG_CONFIG_HOME:-$HOME/.config}/nvim/plugged"'))
Plug 'tpope/vim-surround'
Plug 'https://github.com/dylnmc/synstack.vim.git' " ctrl-p under word to see syntax
Plug 'preservim/nerdtree'
Plug 'junegunn/goyo.vim'
Plug 'jreybert/vimagit'
Plug 'lukesmithxyz/vimling'
Plug 'vimwiki/vimwiki'
Plug 'tpope/vim-commentary'
Plug 'ap/vim-css-color'
Plug 'JuliaEditorSupport/julia-vim'
" vim latex
Plug 'lervag/vimtex'
" markdown
Plug 'godlygeek/tabular'
Plug 'preservim/vim-markdown'

" Math in markdown is handled by after/syntax/markdown.vim (flat orange, no
" tex sub-syntax). Leave vim-markdown's own math off: it does
" `syn include @tex syntax/tex.vim`, which pulls in vimtex's tex syntax and
" its conceal rules (\Delta -> D, ^2 -> superscript, ...).
let g:vim_markdown_math = 0

" Keep the literal LaTeX source visible.
" NOTE: g:tex_conceal only affects the *builtin* tex syntax. vimtex ships its
" own syntax/tex.vim and ignores it, so g:vimtex_syntax_conceal_disable is the
" knob that actually stops \Delta from rendering as a unicode delta.
let g:vimtex_syntax_conceal_disable = 1
let g:tex_conceal = ''

" Conceal for markdown-style links: [index](index) collapses to `index`.
" This is independent of the math conceal above, so both can be had at once.
" 'conceallevel' stays 0 globally (so tex/other filetypes are untouched) and is
" raised per-buffer for markdown/vimwiki further down.
let g:vim_markdown_conceal = 1
let g:vim_markdown_conceal_code_blocks = 0
set conceallevel=0

Plug 'dkarter/bullets.vim' "bullets in markdown
" Bullets.vim
let g:bullets_enabled_file_types = [
    \ 'markdown'
    \]
"Remove the + bullet so * always indents as *
let g:bullets_outline_levels = ['ROM', 'ABC', 'num', 'abc', 'rom', 'std-', 'std*']
" latex
let g:tex_flavor='latex'
let g:vimtex_view_method='zathura'
if has('mac')
	" macOS has no X11/xdotool, which the plain 'zathura' method needs
	let g:vimtex_view_method='zathura_simple'
endif
let g:vimtex_quickfix_mode=0
" let g:Tex_CompileRule_pdf='pdflatex --output-directory=/tmp -aux-directory=/tmp -interaction=nonstopmode $*'
let g:Tex_CompileRule_pdf='pdflatex -interaction=nonstopmode $*'
"set conceallevel=1
"let g:tex_conceal='abdmg'

" lightline
if exists('g:vscode')
    " VSCode
else
    " ordinary Neovim
    Plug 'itchyny/lightline.vim'
	" source ~/.config/nvim/colors/dark_purple.vim (causes problems)
	let g:lightline = {
	"\ 'colorscheme': 'Tomorrow_Night_Blue',
	"\ 'colorscheme': 'lightline_pink',
	\ 'colorscheme': 'chicago95',
	\ 'mode_map': {
	\ 'n' : '普通的',
	\ 'i' : '插入',
	\ 'R' : 'R',
	\ 'v' : '視覺的',
	\ 'V' : 'VL',
	\ "\<C-v>": 'VB',
	\ 'c' : '命令',
	\ 's' : 'S',
	\ 'S' : 'SL',
	\ "\<C-s>": 'SB',
	\ 't': 'T',
	\},
	\   'active': {
	\    'left' :[[ 'mode'],
	\             [ 'readonly', 'filename', 'modified' ]],
	\    'right':[[ 'filetype', 'percent', 'lineinfo' ], [ 'cocstatus' ]]
	\   },
	\}
	" Wiki viewer extras: rendered tables + inline images. Only loaded inside
	" kitty (the `vw` command); declared with {'on': []} elsewhere so st
	" nvim stays unchanged and :PlugClean in st won't delete them.
	let g:wiki_kitty = !empty($KITTY_WINDOW_ID)
	Plug 'MeanderingProgrammer/render-markdown.nvim', g:wiki_kitty ? {} : {'on': []}
	Plug '3rd/image.nvim', g:wiki_kitty ? {} : {'on': []}
	call plug#end()
	if g:wiki_kitty
		lua pcall(require, 'wikiview')
	endif

	" lightline colors
	let s:base3 = '#ffffff'
	let s:base23 = '#ffffff'
	let s:base2 = '#ffffff'
	let s:base1 = '#ffffff'
	let s:base0 = '#ffffff'
	let s:base00 = '#862ca0'
	let s:base01 = '#862ca0'
	let s:base02 = '#906a9b'
	let s:base023 = '#862ca0'
	let s:base03 = '#002451'
	let s:red = '#ff9da4'
	let s:orange = '#ffc58f'
	let s:yellow = '#ffeead'
	let s:green = '#d1f1a9'
	let s:cyan = '#99ffff'
	let s:blue = '#ebbbff'
	let s:magenta = '#87ffff'
	let s:p = {'normal': {}, 'inactive': {}, 'insert': {}, 'replace': {}, 'visual': {}, 'tabline': {}}
	let s:p.normal.left = [ [ s:base023, s:blue ], [ s:base3, s:base01 ] ]
	let s:p.normal.right = [ [ s:base02, s:base1 ], [ s:base2, s:base01 ] ]
	let s:p.inactive.right = [ [ s:base02, s:base0 ], [ s:base1, s:base01 ] ]
	let s:p.inactive.left =  [ [ s:base02, s:base0 ], [ s:base00, s:base03 ] ]
	let s:p.insert.left = [ [ s:base023, s:green ], [ s:base3, s:base01 ] ]
	let s:p.replace.left = [ [ s:base023, s:orange ], [ s:base3, s:base01 ] ]
	let s:p.visual.left = [ [ s:base023, s:magenta ], [ s:base3, s:base01 ] ]
	let s:p.normal.middle = [ [ s:base1, s:base02 ] ]
	let s:p.inactive.middle = [ [ s:base0, s:base02 ] ]
	let s:p.tabline.left = [ [ s:base2, s:base01 ] ]
	let s:p.tabline.tabsel = [ [ s:base2, s:base03 ] ]
	let s:p.tabline.middle = [ [ s:base01, s:base1 ] ]
	let s:p.tabline.right = copy(s:p.normal.right)
	let s:p.normal.error = [ [ s:base023, s:red ] ]
	let s:p.normal.warning = [ [ s:base023, s:yellow ] ]
	let g:lightline#colorscheme#lightline_pink#palette = lightline#colorscheme#fill(s:p)

	" lightline chicago95: Win95 title-bar/taskbar look, palette from joesuk.github.io
	let s:white  = '#ffffff'
	let s:black  = '#000000'
	let s:silver = '#c0c0c0'
	let s:gray   = '#808080'
	let s:navy   = '#000080'
	let s:teal   = '#008080'
	let s:purple = '#800080'
	let s:maroon = '#800000'
	let s:yellow = '#ffff00'
	let s:c = {'normal': {}, 'inactive': {}, 'insert': {}, 'replace': {}, 'visual': {}, 'tabline': {}}
	let s:c.normal.left    = [ [ s:white, s:navy, 'bold' ], [ s:navy, s:silver ] ]
	let s:c.normal.middle  = [ [ s:navy, s:silver ] ]
	let s:c.normal.right   = [ [ s:white, s:navy ], [ s:navy, s:silver ] ]
	let s:c.insert.left    = [ [ s:white, s:teal, 'bold' ], [ s:navy, s:silver ] ]
	let s:c.visual.left    = [ [ s:white, s:purple, 'bold' ], [ s:navy, s:silver ] ]
	let s:c.replace.left   = [ [ s:white, s:maroon, 'bold' ], [ s:navy, s:silver ] ]
	let s:c.inactive.left  = [ [ s:silver, s:gray ], [ s:silver, s:gray ] ]
	let s:c.inactive.middle = [ [ s:silver, s:gray ] ]
	let s:c.inactive.right = [ [ s:silver, s:gray ], [ s:silver, s:gray ] ]
	let s:c.tabline.left   = [ [ s:navy, s:silver ] ]
	let s:c.tabline.tabsel = [ [ s:white, s:navy, 'bold' ] ]
	let s:c.tabline.middle = [ [ s:navy, s:silver ] ]
	let s:c.tabline.right  = [ [ s:white, s:navy ] ]
	let s:c.normal.error   = [ [ s:white, s:maroon ] ]
	let s:c.normal.warning = [ [ s:navy, s:yellow ] ]
	" Explicit 256-color values (no truecolor, see the end of this file);
	" lightline's own guesses land on the wrong colors.
	let s:cterm = {s:white: 231, s:black: 16, s:silver: 250, s:gray: 244,
		\ s:navy: 18, s:teal: 30, s:purple: 90, s:maroon: 88, s:yellow: 226}
	for s:mode in values(s:c)
		for s:part in values(s:mode)
			for s:m in s:part
				call insert(s:m, s:cterm[s:m[1]], 2)
				call insert(s:m, s:cterm[s:m[0]], 2)
			endfor
		endfor
	endfor
	let g:lightline#colorscheme#chicago95#palette = lightline#colorscheme#fill(s:c)
endif

" lightline colors
let s:base3 = '#ffffff'
let s:base23 = '#ffffff'
let s:base2 = '#ffffff'
let s:base1 = '#ffffff'
let s:base0 = '#ffffff'
let s:base00 = '#862ca0'
let s:base01 = '#862ca0'
let s:base02 = '#906a9b'
let s:base023 = '#862ca0'
let s:base03 = '#002451'
let s:red = '#ff9da4'
let s:orange = '#ffc58f'
let s:yellow = '#ffeead'
let s:green = '#d1f1a9'
let s:cyan = '#99ffff'
let s:blue = '#ebbbff'
let s:magenta = '#87ffff'
let s:p = {'normal': {}, 'inactive': {}, 'insert': {}, 'replace': {}, 'visual': {}, 'tabline': {}}
let s:p.normal.left = [ [ s:base023, s:blue ], [ s:base3, s:base01 ] ]
let s:p.normal.right = [ [ s:base02, s:base1 ], [ s:base2, s:base01 ] ]
let s:p.inactive.right = [ [ s:base02, s:base0 ], [ s:base1, s:base01 ] ]
let s:p.inactive.left =  [ [ s:base02, s:base0 ], [ s:base00, s:base03 ] ]
let s:p.insert.left = [ [ s:base023, s:green ], [ s:base3, s:base01 ] ]
let s:p.replace.left = [ [ s:base023, s:orange ], [ s:base3, s:base01 ] ]
let s:p.visual.left = [ [ s:base023, s:magenta ], [ s:base3, s:base01 ] ]
let s:p.normal.middle = [ [ s:base1, s:base02 ] ]
let s:p.inactive.middle = [ [ s:base0, s:base02 ] ]
let s:p.tabline.left = [ [ s:base2, s:base01 ] ]
let s:p.tabline.tabsel = [ [ s:base2, s:base03 ] ]
let s:p.tabline.middle = [ [ s:base01, s:base1 ] ]
let s:p.tabline.right = copy(s:p.normal.right)
let s:p.normal.error = [ [ s:base023, s:red ] ]
let s:p.normal.warning = [ [ s:base023, s:yellow ] ]
let g:lightline#colorscheme#lightline_pink#palette = lightline#colorscheme#fill(s:p)

" for lightline
set runtimepath+=~/.config/nvim/plugged/lightline
" colorscheme
" colorscheme vim
" colorscheme lightline_pink
colorscheme vim

" st light mode only (dark keeps the truecolor colorscheme above): when the
" terminal reports a light background, drop truecolor and color syntax by role
" with terminal colors 0-15, which st's light palette gives distinct readable
" inks:
"   8 dim grey   9 red   10 green   11 yellow/ochre   12 blue
"  13 magenta   14 teal   0 background (text on colored backgrounds)
function! s:SyntaxColors() abort
	" general
	hi Comment      ctermfg=8  ctermbg=NONE cterm=italic
	hi Constant     ctermfg=13 cterm=NONE
	hi String       ctermfg=13 cterm=NONE
	hi Identifier   ctermfg=12 cterm=NONE
	hi Statement    ctermfg=11 cterm=NONE
	hi PreProc      ctermfg=14 cterm=NONE
	hi Type         ctermfg=10 cterm=NONE
	hi Special      ctermfg=9  cterm=NONE
	hi Delimiter    ctermfg=8  cterm=NONE
	hi Underlined   ctermfg=12 cterm=underline
	hi Title        ctermfg=9  cterm=bold
	hi Todo         ctermfg=0  ctermbg=11 cterm=bold
	hi Error        ctermfg=0  ctermbg=1  cterm=NONE
	hi ErrorMsg     ctermfg=0  ctermbg=1  cterm=NONE
	hi WarningMsg   ctermfg=9  ctermbg=NONE
	hi LineNr       ctermfg=8
	hi CursorLineNr ctermfg=11 cterm=bold
	hi NonText      ctermfg=8
	hi SpecialKey   ctermfg=8
	hi EndOfBuffer  ctermfg=8
	hi Folded       ctermfg=8  ctermbg=NONE
	hi Search       ctermfg=0  ctermbg=11 cterm=NONE
	hi IncSearch    ctermfg=0  ctermbg=9  cterm=NONE
	hi CurSearch    ctermfg=0  ctermbg=9  cterm=NONE
	hi MatchParen   ctermfg=0  ctermbg=14 cterm=NONE
	hi SpellBad     ctermfg=9  ctermbg=NONE cterm=underline
	hi SpellCap     ctermfg=12 ctermbg=NONE cterm=underline
	hi SpellRare    ctermfg=13 ctermbg=NONE cterm=underline
	hi SpellLocal   ctermfg=14 ctermbg=NONE cterm=underline
	" vimtex
	hi texCmd            ctermfg=12 cterm=NONE
	hi texCmdType        ctermfg=14 cterm=NONE
	hi texCmdEnv         ctermfg=11 cterm=bold
	hi texEnvArgName     ctermfg=11 cterm=NONE
	hi texMathEnvArgName ctermfg=11 cterm=NONE
	hi texCmdPart        ctermfg=9  cterm=bold
	hi texPartArgTitle   ctermfg=NONE cterm=bold
	hi texCmdRef         ctermfg=14 cterm=NONE
	hi texRefArg         ctermfg=10 cterm=NONE
	hi texArg            ctermfg=10 cterm=NONE
	hi texOpt            ctermfg=8  cterm=NONE
	hi texDelim          ctermfg=8  cterm=NONE
	hi texMathZone       ctermfg=13 cterm=NONE
	hi texMathDelim      ctermfg=13 cterm=bold
	hi texMathDelimZone  ctermfg=13 cterm=bold
	hi texMathCmd        ctermfg=12 cterm=NONE
	hi texMathOper       ctermfg=9  cterm=NONE
	hi texSpecialChar    ctermfg=9  cterm=NONE
	hi texSymbol         ctermfg=9  cterm=NONE
	hi texParm           ctermfg=9  cterm=NONE
	" markdown / vimwiki math (after/syntax/markdown.vim), same as tex math
	hi MarkdownMath      ctermfg=13 cterm=NONE
	" ctermfg=0 (the background color) stays readable on 13
	hi Visual ctermfg=0 ctermbg=13 cterm=bold
	" current line: underline only, never a gray bar
	hi CursorLine ctermbg=NONE cterm=underline
endfunction
let s:light = 0
" Neovim sets 'background' from the terminal's reply: at startup, and again
" whenever st flips a window (Alt+Shift+L sends a mode-2031 theme report).
function! s:Theme() abort
	let l:light = &background ==# 'light'
	" dark at startup: nothing to change
	if l:light == s:light && (l:light || &termguicolors)
		return
	endif
	let s:light = l:light
	let &termguicolors = !l:light
	colorscheme vim
	" no nested ColorScheme event here: apply what its handlers would
	if l:light
		call s:SyntaxColors()
	else
		hi Visual guifg=#000000 guibg=#ff9500 gui=NONE cterm=bold ctermbg=13 ctermfg=15
	endif
	if exists('g:loaded_lightline')
		call lightline#update()
		call lightline#highlight()
	endif
	" repaint, or lines drawn in the old colors stay until the next redraw
	redraw!
endfunction
augroup syntaxcolors
	autocmd!
	autocmd ColorScheme * if s:light | call s:SyntaxColors() | endif
	autocmd OptionSet background call s:Theme()
	autocmd VimEnter * call s:Theme()
augroup END

" Markdown inline math is defined in after/syntax/markdown.vim -- an
" `autocmd Syntax markdown syntax match ...` here does NOT survive, because
" syntax.vim's own `au Syntax * call s:SynSet()` is registered by `syntax on`
" *after* this file's autocmds, and SynSet starts with `syn clear`.

" Concealing (collapsed [foo](bar) links) only in markdown/vimwiki buffers.
" Drop `markdown,` here if you want plain .md files left fully expanded.
augroup MarkdownConceal
  autocmd!
  autocmd FileType markdown,vimwiki setlocal conceallevel=2 concealcursor=
augroup END

set title
set guifont=Geist\ Mono:h14 " only used by GUI frontends; terminal nvim inherits st's font
"set go=a "gui options=a, needed for visual mode copy/paste to other apps
set mouse=a " mouse enabled
set hlsearch
set clipboard+=unnamedplus
set noshowmode "showing visual/insert mode
set noruler "don't show the cursor position all the time
set cursorline "emphasize current cursor line
set laststatus=2
set noshowcmd
set ignorecase
set incsearch  " do incremental searching
set history=50 " keep 50 lines of command line history
set backup     " keep a backup file
" tell vim where to put its backup files
set backupdir=~/dox/vim_temp
" tell vim where to put swap files
set dir=~/dox/vim_temp
"set spell
set smartcase " ignore ignorecase if search contains uppercase
set wrap
set wrapmargin=0
set ma


" Some basics:
	nnoremap c "_c
	set nocompatible
	filetype plugin on
	syntax on
	set encoding=utf-8
	set number relativenumber
" Enable autocompletion:
	set wildmode=longest,list,full
" Disables automatic commenting on newline:
	autocmd FileType * setlocal formatoptions-=c formatoptions-=r formatoptions-=o
" Perform dot commands over visual blocks:
	vnoremap . :normal .<CR>
" Goyo plugin makes text more readable when writing prose:
	"map <leader>f :Goyo \| set bg=light \| set linebreak<CR>
" Spell-check set to <leader>o, 'o' for 'orthography':
	map <leader>o :setlocal spell! spelllang=en_us<CR>
" Splits open at the bottom and right, which is non-retarded, unlike vim defaults.
	set splitbelow splitright
" source vimrc keybind
	map <leader>sc :source $MYVIMRC<CR>

" Nerd tree
	map <leader>n :NERDTreeToggle<CR>
	autocmd bufenter * if (winnr("$") == 1 && exists("b:NERDTree") && b:NERDTree.isTabTree()) | q | endif
	let NERDTreeBookmarksFile = stdpath('data') . '/NERDTreeBookmarks'

" vimling:
	"nm <leader>d :call ToggleDeadKeys()<CR>
	"imap <leader>d <esc>:call ToggleDeadKeys()<CR>a
	"nm <leader>i :call ToggleIPA()<CR>
	"imap <leader>i <esc>:call ToggleIPA()<CR>a
	"nm <leader>q :call ToggleProse()<CR>

" Shortcutting split navigation, saving a keypress:
	map <C-h> <C-w>h
	map <C-j> <C-w>j
	map <C-k> <C-w>k
	map <C-l> <C-w>l

" Replace ex mode with gq
	map Q gq

" Check file in shellcheck:
	"map <leader>s :!clear && shellcheck -x %<CR>

" Open my bibliography file in split
	map <leader>b :vsp<space>$BIB<CR>
	map <leader>r :vsp<space>$REFER<CR>

" Replace all is aliased to S.
	nnoremap S :%s//g<Left><Left>

" Compile document, be it groff/LaTeX/markdown/etc.
	map <leader>c :w! \| !compiler "%:p"<CR>

" autocompile groff on save
au BufWritePost,BufFilePost *.ms !groff -ms % -T pdf > %:r.pdf
au BufWritePost,BufFilePost *.mom !groff -mom % -T pdf > %:r.pdf

" Open corresponding .pdf/.html or preview
	map <leader>p :!opout "%:p"<CR>

" Runs a script that cleans out tex build files whenever I close out of a .tex file.
	autocmd VimLeave *.tex !texclear %

" Ensure files are read as what I want:
	let g:vimwiki_ext2syntax = {'wiki': 'markdown','.Rmd': 'markdown', '.rmd': 'markdown','.md': 'markdown', '.markdown': 'markdown', '.mdown': 'markdown'}
	map <leader>v :VimwikiIndex<CR>
	let g:vimwiki_list = [{'path': '~/dox/wiki', 'syntax': 'markdown', 'ext': '.md'}]
	let g:vimwiki_global_ext = 0 " don't set all .md files as vimwiki type

	autocmd BufRead,BufNewFile /tmp/calcurse*,~/.calcurse/notes/* set filetype=markdown
autocmd BufRead,BufNewFile *.ms,*.me,*.mom,*.man set filetype=groff
autocmd BufRead,BufNewFile *.tex set filetype=tex

" Keep Markdown highlighting, but don't override Vimwiki's filetype
au BufRead,BufWinEnter,BufNewFile *.{md,mdx,mdown,mkd,mkdn,markdown,mdwn} setlocal syntax=markdown

	" open folds by default in vim
	au BufRead * normal zR


" vim-latex commands
	onoremap <silent> i$ :<c-u>normal! T$vt$<cr>
	vnoremap i$ T$ot$

" vimwiki commands
	map <leader>. :lnext<CR>
	map <leader>, :lprev<CR>

" Save file as sudo on files that require root permission
	cabbrev w!! execute 'silent! write !sudo tee % >/dev/null' <bar> edit!

" Enable Goyo by default for mutt writing
	autocmd BufRead,BufNewFile /tmp/neomutt* :Goyo 80 | call feedkeys("jk")
	autocmd BufRead,BufNewFile /tmp/neomutt* map ZZ :Goyo!\|x!<CR>
	autocmd BufRead,BufNewFile /tmp/neomutt* map ZQ :Goyo!\|q!<CR>

" Automatically deletes all trailing whitespace and newlines at end of file on save. & reset cursor position
 	autocmd BufWritePre * let currPos = getpos(".")
	autocmd BufWritePre * %s/\s\+$//e
	autocmd BufWritePre * %s/\n\+\%$//e
  autocmd BufWritePre *.[ch] %s/\%$/\r/e " add trailing newline for ANSI C standard
  autocmd BufWritePre *neomutt* %s/^--$/-- /e " dash-dash-space signature delimiter in emails
  	autocmd BufWritePre * cal cursor(currPos[1], currPos[2])

" When shortcut files are updated, renew bash and ranger configs with new material:
	autocmd BufWritePost bm-files,bm-dirs !shortcuts
" Run xrdb whenever Xdefaults or Xresources are updated.
	autocmd BufRead,BufNewFile Xresources,Xdefaults,xresources,xdefaults set filetype=xdefaults
	"autocmd BufWritePost Xresources,Xdefaults,xresources,xdefaults !xrdb %
" Recompile dwmblocks on config edit.
	autocmd BufWritePost ~/.local/src/dwmblocks/config.h !cd ~/.local/src/dwmblocks/; sudo make install && { killall -q dwmblocks;setsid -f dwmblocks }
	autocmd BufWritePost ~/.config/headers/dwmblocks_config.h !cd ~/.local/src/dwmblocks/; sudo make install && { killall -q dwmblocks;setsid -f dwmblocks }
	autocmd BufWritePost ~/.config/nvim/init.vim !cd ~/; git add ~/.config/nvim/init.vim && git commit -m "nvim update"
	autocmd BufWritePost ~/.local/bin/statusbar/sb-days !cd ~/; git add ~/.local/bin/statusbar/sb-days && git commit -m "sbdays"
	autocmd BufWritePost ~/.local/bin/statusbar/sb-fin !cd ~/; git add ~/.local/bin/statusbar/sb-fin && git commit -m "finance scripts"
	autocmd BufWritePost ~/acheat.mom !cd ~/; git add acheat.mom && git commit -m "acheat"
	autocmd BufWritePost ~/bootstrap/progs.csv !cd ~/; git add ~/bootstrap/progs.csv && git commit -m "progs.csv"
	autocmd BufWritePost ~/texmf/tex/latex/joe/joe_notes_preamble.tex !cd ~/texmf; git add ~/texmf/tex/latex/joe/joe_notes_preamble.tex && git commit -m "texmf joe_notes"
	autocmd BufWritePost ~/texmf/tex/latex/joe/joe_macros.sty !cd ~/texmf; git add ~/texmf/tex/latex/joe/joe_macros.sty && git commit -m "texmf joe macros"
	autocmd BufWritePost ~/texmf/tex/latex/joe/bandit_macros.sty !cd ~/texmf; git add ~/texmf/tex/latex/joe/bandit_macros.sty && git commit -m "texmf bandit macros"
	autocmd BufWritePost ~/texmf/tex/latex/joe/joe_article_preamble.tex !cd ~/texmf; git add ~/texmf/tex/latex/joe/joe_article_preamble.tex && git commit -m "texmf article macros"
	autocmd BufWritePost ~/.gitignore !cd ~/; git add .gitignore && git commit -m "gitignore"

" Turns off highlighting on the bits of code that are changed, so the line that is changed is highlighted but the actual text that has changed stands out on the line and is readable.
if &diff
    highlight! link DiffText MatchParen
endif

" Function for toggling the bottom statusbar:
let s:hidden_all = 0
function! ToggleHiddenAll()
    if s:hidden_all  == 0
        let s:hidden_all = 1
        set noshowmode
        set noruler
        set laststatus=0
        set noshowcmd
    else
        let s:hidden_all = 0
        set showmode
        set ruler
        set laststatus=2
        set showcmd
    endif
endfunction
" but disable the above function since never use
" nnoremap <leader>h :call ToggleHiddenAll()<CR>

" toggle wrap
" Make \w toggle through the three wrapping modes.
function ToggleWrap()
 if (&wrap == 1)
   if (&linebreak == 0)
     set linebreak
   else
     set nowrap
   endif
 else
   set wrap
   set nolinebreak
 endif
endfunction

map <leader>w :call ToggleWrap()<CR>

" ensure vim opens links with firefox
let g:netrw_browsex_viewer= "firefox"
" Load command shortcuts generated from bm-dirs and bm-files via shortcuts script.
" Here leader is ";".
" So ":vs ;cfz" will expand into ":vs /home/<user>/.config/zsh/.zshrc"
" if typed fast without the timeout.
silent! source ~/.config/nvim/shortcuts.vim

" disable \ww to open vimwiki
 map <leader>ww <Nop>

 " Automatically change the current working directory
 set autochdir

 " split up line by sentences
map <leader>ss :s/\.\ /\.\ \r/g<CR>

" for overleafs, rsync and then git push
map <leader>gp :! rsync -av --progress ~/dox/res/bibs/ bibs && rsync -av --progress  ~/texmf/tex/latex/joe/ joe && git add . && git commit -a --allow-empty-message -m '' && git push origin<CR>
map <leader>gs :! rsync -av --progress ~/dox/res/bibs/ bibs && rsync -av --progress ~/texmf/tex/latex/joe/ joe && rsync -av --progress ~/texmf/bibtex/bst/natbib/joe.bst joe.bst<CR>

function! ShowColourSchemeName()
    try
        echo g:colors_name
    catch /^Vim:E121/
        echo "default"
    endtry
endfunction


" Visual selection colors
hi Visual guifg=#000000 guibg=#ff9500 gui=NONE cterm=bold ctermbg=13 ctermfg=15

" set termguicolors
" (st light mode turns it off again, see s:LightTheme)
set termguicolors

" tex autocomplete on \Cref show equation number first
function! s:CompareSectionNums(a, b)
  let a_parts = split(a:a[0], '\.')
  let b_parts = split(a:b[0], '\.')
  let i = 0
  while i < len(a_parts) && i < len(b_parts)
    let ap = a_parts[i]
    let bp = b_parts[i]
    " Compare numerically if both are pure numbers, else alphabetically
    if ap =~ '^\d\+$' && bp =~ '^\d\+$'
      let diff = str2nr(ap) - str2nr(bp)
    else
      let diff = ap < bp ? -1 : ap > bp ? 1 : 0
    endif
    if diff != 0 | return diff | endif
    let i += 1
  endwhile
  return len(a_parts) - len(b_parts)
endfunction

function! MyTexComplete(findstart, base)
  if a:findstart
    return vimtex#complete#omnifunc(1, '')
  endif

  let line = getline('.')
  let col = col('.') - 1
  if line[:col] =~ '\\cite[tp\*]*{'
    return vimtex#complete#omnifunc(0, a:base)
  endif

  let items = vimtex#complete#omnifunc(0, a:base)
  let numbered_items = []
  let other_items = []
  for item in items
    let menu = get(item, 'menu', '')
    let type_str = matchstr(menu, '^\w\+')
    " Match (N) for equations, or alphanumeric dotted like A.1, 3.1.2 for sections
    let num_str = matchstr(menu, '(\zs\d\+\ze)\|[A-Za-z] \zs[A-Za-z0-9]\+\(\.[A-Za-z0-9]\+\)*\ze ')
    if !empty(num_str)
      let short_type = strpart(type_str, 0, 3)
      let display = printf('%s.(%s): %s', short_type, num_str, item.word)
      let newitem = {'word': item.word, 'abbr': display, 'menu': menu}
      call add(numbered_items, [num_str, newitem])
    else
      call add(other_items, item)
    endif
  endfor

  call sort(numbered_items, function('s:CompareSectionNums'))
  return map(numbered_items, {_, v -> v[1]}) + other_items
endfunction

augroup MyTexOmni
  autocmd!
  autocmd BufEnter,BufWinEnter,FileType tex setlocal omnifunc=MyTexComplete
augroup END

inoremap <C-x>o <C-x><C-o>

" vim latex ignore/suppress hbox full warnings
let g:vimtex_quickfix_ignore_filters = [
  \ 'Underfull',
  \ 'Overfull',
\ ]
