" Turn on relative line numbers
set number
set relativenumber

" ...except for terminal
autocmd TermOpen * setlocal nonumber norelativenumber

" Set tab to 4 characters
set tabstop=4 softtabstop=4 shiftwidth=4 expandtab

" ...except for typescript and proto...
autocmd FileType javascript,typescript,proto setlocal tabstop=2 softtabstop=2 shiftwidth=2

" ...and for Go, where tabs are default
autocmd FileType go setlocal noexpandtab tabstop=4 softtabstop=4 shiftwidth=4

" Install plugins
call plug#begin()
Plug 'preservim/nerdtree', { 'on': 'NERDTreeToggle' }
Plug 'Xuyuanp/nerdtree-git-plugin'
Plug 'neovim/nvim-lspconfig'
Plug 'whatyouhide/vim-gotham'
Plug 'sedm0784/vim-resize-mode'
Plug 'tpope/vim-fugitive'
Plug 'rootkiter/vim-hexedit'
Plug 'nvim-lua/plenary.nvim'
Plug 'nvim-telescope/telescope.nvim' ", { 'tag': '0.1.4' }
Plug 'mfussenegger/nvim-dap'
Plug 'vim-scripts/DrawIt'
Plug 'lukas-reineke/lsp-format.nvim'
Plug 'tribela/vim-transparent'
Plug 'stevearc/aerial.nvim'
" Plug 'mfussenegger/nvim-dap' " TODO: learn
Plug 'github/copilot.vim'
Plug 'nomnivore/ollama.nvim'
call plug#end()

" Load lspconfig (must be after plug#end())
luafile $HOME/.config/nvim/lspconfig.lua

" Set colorscheme
colorscheme gotham256

" Define leader as \
let mapleader='\'

" :gu finds function usages
nnoremap gu :Telescope lsp_references<Return>

" Leader + f opens / closes nerdtree
nnoremap <Leader>f :NERDTreeToggle<Return>

" REMOVED: tagbar sucks
" " Leader + j opens / closes tagbar
" nnoremap <Leader>j :TagbarToggle<Return>

" Leader + j opens / closes aerial
nnoremap <Leader>j :AerialToggle!<Return>

" Leader + t/T opens terminal in new horizontal/vertical split
nnoremap <Leader>t :split<Return>:terminal<Return>
nnoremap <Leader>T :vsplit<Return>:terminal<Return>

" Set horizontal/vertical split to down/right
set splitright
set splitbelow

" Leader + q closes current buffer and switches to next available
" Leader + q saves current buffer and switches to next available
" Leader + d closes current buffer and window
nnoremap <Leader>q :bp<Bar>sp<Bar>bn<Bar>bd!<Return>
nnoremap <Leader>w :w!<Return>:bp<Bar>sp<Bar>bn<Bar>bd!<Return>
nnoremap <Leader>d :bp<Bar>sp<Bar>bn<Bar>bd!<Return>:q<Return>

" Leader + n/p opens next/previous buffer
nnoremap <Leader>n :bn<Return>
nnoremap <Leader>p :bp<Return>

" Esc in terminal mode switches to normal mode
tnoremap <Esc> <C-\><C-n>

" Double Esc turns off search highlighting
nnoremap <Esc><Esc> :nohlsearch<Return>

" Enable mouse
set mouse=a

" Synchronize with system clipboard
set clipboard+=unnamedplus

" Ctrl+C copies selection in visual mode
vnoremap <C-c> y

" Leader + r removes the \r characters
nnoremap <Leader>r :%s:\r:

" Leader + m runs :make
nnoremap <Leader>m :make<Return>
" ...except in .go files
" autocmd FileType go nnoremap <Leader>m :GoBuild<Return>

" Show vertical line at 80th column
:set colorcolumn=80
:highlight ColorColumn ctermbg=237

" Auto format comments
set formatoptions+=r

" Browse buffers with leader-b
nnoremap <Leader>b :Telescope buffers<Return>

" Allow indentation folding
set foldmethod=indent foldlevel=99

" Append relative line number
function! AppendProtoFields()
  let lnum = line('.') - line("'<") + 1
  execute "normal! A = " . lnum . ";"
endfunction

" Function to clean clipboard content
function! CleanClipboard()
  let @+ = substitute(getreg('+'), '\r', '', 'g')
endfunction

" " Map the paste command to use the clean clipboard function
" nnoremap p :call CleanClipboard()<Return>p
" vnoremap p :call CleanClipboard()<Return>gvp

:command LspFormat lua vim.lsp.buf.format()

" Do not overwrite buffer on paste
vnoremap p "_dP

" Run commands from buffer
function! OpenTerminalsFromBuffer()
  let lines = getline(1, '$')

  for i in range(len(lines))
    if i == 0
      execute 'vsplit | terminal ' . lines[i]
    else
      execute 'split | terminal ' . lines[i]
    endif
  endfor
endfunction

" Add shortcut for git add
:command Gadd Git add %

" Reset LSP on leader-l
nnoremap <Leader>l :LspRestart<Return>

" Set 100MB max memory for patterns
set maxmempattern=100000
