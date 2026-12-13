let s:__HERE = fnamemodify(resolve(expand('<sfile>:p')), ':h')
let s:__SCRIPTS = s:__HERE . '/scripts'
let s:__OTHER   = s:__HERE . '/other'
let s:GLOBALS   = [
    \ 'base', 'keys', 'lsp',
    \ 'helper/remember',
    \ 'helper/indent',
    \ 'plugin/defs',
    \ 'plugin/ultisnippets',
    \ ]
let s:FILETYPES = ['python', 'markdown', 'ai', 'sh', 'css', 'wiki', 'talk', 'rust']

function! s:__source(path)
    execute 'source ' . s:__SCRIPTS . '/' . a:path . '.vim'
endfunction

function! s:__globals()
    for script in s:GLOBALS
        call s:__source(script)
    endfor
endfunction

function! s:__filetypes()
    augroup InitFileTypes
        autocmd!
        for ft in s:FILETYPES
            execute 'autocmd FileType ' . ft . ' call s:__source("filetype/' . ft . '")'
            execute 'autocmd FileType ' . ft . ' if filereadable(s:__SCRIPTS . "/syntax/' . ft . '.vim") | call s:__source("syntax/' . ft . '") | endif'
            execute 'autocmd BufRead,BufNewFile *.' . ft . ' set filetype=' . ft
        endfor
    augroup END
endfunction

function! s:__init__()
    call s:__globals()
    call s:__filetypes()
    autocmd BufEnter * startinsert
endfunction

call s:__init__()
