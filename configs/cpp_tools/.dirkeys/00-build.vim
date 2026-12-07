" ============================================================================
" cpp_tools 项目快捷键
" <Leader>r  构建 + 安装到当前项目目录
" ============================================================================

" 项目根 = .dirkeys 的上一级
let s:root = fnamemodify(expand('<sfile>:p:h:h'), ':p')
let s:build_dir = s:root . 'build/'
let s:install_dir = s:root . 'install/'

" <Leader>r —— 配置 + 构建 + 安装
nnoremap <silent> <Leader>r :call <SID>CppToolsRun()<CR>

function! s:CppToolsRun() abort
  " 1. 切到项目根
  execute 'lcd ' . fnameescape(s:root)

  " 2. 首次生成构建目录（Ninja 优先，缺失则回退 Makefiles）
  if !isdirectory(s:build_dir)
    let l:gen = executable('ninja') ? 'Ninja' : 'Unix Makefiles'
    let l:cmd = 'cmake -S . -B build -DCMAKE_BUILD_TYPE=Release'
          \ . ' -DCMAKE_INSTALL_PREFIX=' . shellescape(s:install_dir)
          \ . ' -G ' . shellescape(l:gen)
    call s:Run(l:cmd, '配置 CMake')
  endif

  " 3. 构建
  if !s:Run('cmake --build build -j' . s:Jobs(), '构建') | return | endif

  " 4. 安装
  if !s:Run('cmake --install build', '安装') | return | endif

  echo '✅ cpp_tools: 构建并安装完成 → ' . s:install_dir . 'bin/'
endfunction

" 统一执行 + 错误捕获
function! s:Run(cmd, label) abort
  echo '▶ ' . a:label . ': ' . a:cmd
  let l:out = system(a:cmd)
  if v:shell_error
    echohl ErrorMsg
    echomsg '❌ ' . a:label . ' 失败 (exit ' . v:shell_error . ')'
    echomsg l:out
    echohl None
    return 0
  endif
  return 1
endfunction

function! s:Jobs() abort
  return has('unix') ? '$(nproc 2>/dev/null || echo 4)' : ''
endfunction