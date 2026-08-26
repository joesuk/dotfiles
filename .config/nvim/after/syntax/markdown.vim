" Inline / display math in markdown (and in vimwiki pages, which are forced to
" `syntax=markdown` in init.vim -- after/syntax/markdown.vim is sourced for
" those too, since :syntax=markdown does `runtime! syntax/markdown.vim`).
"
" These are flat matches with `contains=NONE`: the whole $...$ span is one
" colour and nothing inside it can be concealed, so \Delta stays \Delta.
" Defined here rather than via `autocmd Syntax markdown` so they land *after*
" the main markdown syntax file's `syn clear`.
"
" The `[^ \t$]` guards mean a run like "$5 and $10" is not treated as math:
" math must not start or end on whitespace.

syn match mdMathInline  /\$[^ \t$]\%([^$]*[^ \t$]\)\?\$/
      \ containedin=ALLBUT,mkdCode,mkdCodeDelimiter,mdMathDisplay contains=NONE
syn match mdMathDisplay /\$\$\_[^$]*\$\$/
      \ containedin=ALLBUT,mkdCode,mkdCodeDelimiter contains=NONE

hi def MarkdownMath guifg=#d19a66 ctermfg=173 gui=NONE cterm=NONE
hi def link mdMathInline  MarkdownMath
hi def link mdMathDisplay MarkdownMath
