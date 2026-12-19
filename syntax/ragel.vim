" Vim syntax file for Ragel
" Language: Ragel
" Maintainer: liubang

if exists("b:current_syntax")
  finish
endif

" Ragel embeds its grammar in a host language. Infer the common *.go.rl,
" *.java.rl, etc. suffixes, and default to C/C++ for plain *.rl files.
let s:host = get(b:, "ragel_host_syntax", get(g:, "ragel_host_syntax", ""))
if empty(s:host)
  let s:name = tolower(expand("%:t"))
  let s:suffix_hosts = {
        \ ".c.rl": "c",
        \ ".cc.rl": "cpp",
        \ ".cpp.rl": "cpp",
        \ ".cxx.rl": "cpp",
        \ ".h.rl": "c",
        \ ".hpp.rl": "cpp",
        \ ".go.rl": "go",
        \ ".java.rl": "java",
        \ ".rb.rl": "ruby",
        \ ".cs.rl": "cs",
        \ ".d.rl": "d",
        \ ".ml.rl": "ocaml",
        \ }
  for [s:suffix, s:language] in items(s:suffix_hosts)
    if strlen(s:name) >= strlen(s:suffix)
          \ && strpart(s:name, strlen(s:name) - strlen(s:suffix)) ==# s:suffix
      let s:host = s:language
      break
    endif
  endfor
  let s:host = empty(s:host) ? "c" : s:host
endif
let b:ragel_host_syntax = s:host

" Load the host syntax normally so code outside %%{ ... }%% keeps its colors.
let s:host_paths = globpath(&runtimepath, "syntax/" . s:host . ".vim", 1, 1)
if !empty(s:host_paths)
  execute "silent source " . fnameescape(s:host_paths[0])
endif

syn case match

" Comments and literals inside FSM specifications.
syn keyword ragelTodo contained TODO FIXME XXX NOTE
syn match ragelComment contained "#.*$" contains=ragelTodo
syn match ragelNumber contained "\<\d\+\>"
syn match ragelNumber contained "\<0[xX]\x\+\>"
syn region ragelString contained start=+"+ skip=+\\"+ end=+"+ end=+$+ contains=ragelEscape
syn region ragelString contained start=+'+ skip=+\\'+ end=+'+ end=+$+ contains=ragelEscape
syn match ragelEscape contained "\\."
syn region ragelCharRange contained matchgroup=ragelCharRangeDelimiter start="\[" skip="\\]" end="\]" contains=ragelEscape
syn match ragelRegex contained "/\%([^/\\]\|\\.\)\+/i\=" contains=ragelEscape

" FSM statements, compiler output commands, and built-in machines.
syn match ragelMachine contained "\<machine\>"
syn match ragelActionKeyword contained "\<action\>"
syn keyword ragelStatement contained alphtype getkey include import export access variable write prepush postpop
syn keyword ragelWriteKeyword contained data exec init start first_final error exports
syn keyword ragelWriteOption contained noerror nofinal noprefix noend nocs
syn keyword ragelExpressionKeyword contained when inwhen outwhen err lerr eof from to
syn keyword ragelBuiltinMachine contained any ascii extend alpha digit alnum lower upper xdigit cntrl graph print punct space null empty
syn keyword ragelActionCommand contained fbreak fcall fentry fexec fgoto fhold fleave fnext fret

" A definition name before :=, :>, or :=>.
syn match ragelName contained "\%(\<\%(machine\|action\)\s\+\)\@<=\h\w*"
syn match ragelLabel contained "\<\h\w*\ze\s*:"
syn match ragelDefinition contained "\<\h\w*\ze\s*:[=>]"

" Action augmentation and regular-language operators.
syn match ragelOperator contained ":=>\|:>>\|:>\|<:\|->\|--\|=>\|\.\."
syn match ragelOperator contained "\%(<>\|[<>@$%]\)[!^~*]\=\ze\s*\%(\h\|\d\|{\|(\)"
syn match ragelOperator contained "[|&*,+?!~]"
syn match ragelOperator contained "|:\|:|\||\*|\*|"
syn match ragelDelimiter contained "[(){}[\],;]"

" Host-language code inside an action. ALLBUT lets the host syntax parse
" comments, strings, nested braces, and keywords within the region.
syn region ragelAction contained matchgroup=ragelDelimiter start="{" end="}" contains=ALLBUT,ragelInline,ragelDirectiveLine

syn cluster ragelGrammar contains=ragelTodo,ragelComment,ragelNumber,ragelString,ragelEscape,ragelCharRange,ragelRegex,ragelStatement,ragelMachine,ragelActionKeyword,ragelWriteKeyword,ragelWriteOption,ragelExpressionKeyword,ragelBuiltinMachine,ragelActionCommand,ragelName,ragelLabel,ragelDefinition,ragelOperator,ragelDelimiter,ragelAction

" Multi-line and single-line FSM specifications.
syn region ragelInline matchgroup=ragelDelimiter start="%%{" end="}%%" contains=@ragelGrammar
syn region ragelDirectiveLine matchgroup=ragelDelimiter start="^\s*%%\ze\s*\a" end="$" contains=@ragelGrammar

syn sync fromstart

hi def link ragelTodo Todo
hi def link ragelComment Comment
hi def link ragelNumber Number
hi def link ragelString String
hi def link ragelEscape SpecialChar
hi def link ragelCharRange String
hi def link ragelCharRangeDelimiter Delimiter
hi def link ragelRegex String
hi def link ragelStatement Statement
hi def link ragelMachine Statement
hi def link ragelActionKeyword Statement
hi def link ragelWriteKeyword PreProc
hi def link ragelWriteOption Type
hi def link ragelExpressionKeyword Conditional
hi def link ragelBuiltinMachine Type
hi def link ragelActionCommand Keyword
hi def link ragelName Function
hi def link ragelLabel Label
hi def link ragelDefinition Function
hi def link ragelOperator Operator
hi def link ragelDelimiter Delimiter

let b:current_syntax = "ragel"
