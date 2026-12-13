function! s:EnableIndentLines()
    setlocal list

    let l:indent_size = &softtabstop > 0 ? &softtabstop : shiftwidth()

    if l:indent_size == 0
        let l:indent_size = &tabstop
    endif

    if &expandtab
        let l:space_pattern = '│' . repeat('\ ', l:indent_size - 1)
        execute 'setlocal listchars=tab:│\ ,leadmultispace:' . l:space_pattern
    else
        setlocal listchars=tab:│\ 
    endif

    highlight! link Whitespace Comment
    highlight! link SpecialKey Comment
    highlight! link NonText Comment
endfunction

augroup IndentLines
    autocmd!
    autocmd FileType,BufWinEnter * call s:EnableIndentLines()
    autocmd OptionSet shiftwidth,tabstop,softtabstop,expandtab call s:EnableIndentLines()
augroup END
