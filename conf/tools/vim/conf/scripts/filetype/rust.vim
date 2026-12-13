if exists('g:rust_lsp_registered') | finish | endif
let g:rust_lsp_registered = 1

function! s:RegisterRustLsp() abort
    if !executable('rust-analyzer') || !exists('*LspAddServer')
        return
    endif

    call LspAddServer([#{
        \ name: 'rust-analyzer',
        \ filetype: 'rust',
        \ path: '$BIN/rust-analyzer',
        \ args: [],
        \ rootSearch: ['Cargo.toml', 'rust-project.json', '.git/']
    \ }])
endfunction

if exists('*LspAddServer')
    call s:RegisterRustLsp()
else
    augroup RustLspSetup
        autocmd!
        autocmd User LspSetup call s:RegisterRustLsp()
    augroup END
endif
