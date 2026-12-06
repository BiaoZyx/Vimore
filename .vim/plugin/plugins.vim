" ============================================================
" 可选插件设置（没装插件时保持静默，不影响 Vim 启动）
" ============================================================
" === yegappan/lsp（Vim 9.0+，可选） ===
if has('vim9script')
    " start 插件会被 Vim 自动加载；opt 插件才需要 packadd
    if empty(globpath(&packpath, 'pack/*/start/lsp', 1, 1))
                \ && !empty(globpath(&packpath, 'pack/*/opt/lsp', 1, 1))
        packadd lsp
    endif
endif

" 注册服务器：插件在 LspSetup 事件里才定义 LspAddServer()，
" 而这个 plugin 文件比 pack 里的插件先加载，所以必须用事件回调。
function! s:VimoreLspRegister() abort
    if !exists('*LspAddServer')
        return
    endif
    " 不让 LSP 插件覆盖 <CR>，否则括号拆分映射会失效
    if exists('*LspOptionsSet')
        call LspOptionsSet({'noNewlineInCompletion': v:true})
    endif
    call LspAddServer([
        \ {
        \   'name': 'clangd',
        \   'filetype': ['c', 'cpp'],
        \   'path': 'clangd',
        \   'args': ['--background-index']
        \ },
        \ {
        \   'name': 'pyright',
        \   'filetype': ['python'],
        \   'path': 'pyright-langserver',
        \   'args': ['--stdio']
        \ },
        \ {
        \   'name': 'bash-language-server',
        \   'filetype': ['sh', 'bash'],
        \   'path': 'bash-language-server',
        \   'args': ['start']
        \ }
        \ ])
endfunction

augroup VimoreLspRegister
    autocmd!
    autocmd User LspSetup call s:VimoreLspRegister()
augroup END

" 如果用户已经先加载了插件（比如放到 opt 里手动 packadd），立即注册一次
call s:VimoreLspRegister()

" 某些启动方式（-es、-S 脚本）VimEnter 不会触发，显式启用一次
if exists('*LspEnable')
    call LspEnable()
else
    call timer_start(0, {-> exists('*LspEnable') ? LspEnable() : 0})
endif
