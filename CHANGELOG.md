# Changelog

## [3.19.0](https://github.com/liubang/nvimrc/compare/v3.18.0...v3.19.0) (2027-01-02)


### Features

* add KeyFinder — fuzzy-searchable command palette for keymaps and commands ([45b46d9](https://github.com/liubang/nvimrc/commit/45b46d960ab852a0b76cc1543a1a9bebbfca4413))
* **core:** add accelerated j/k movement ([d778094](https://github.com/liubang/nvimrc/commit/d778094714cfad2b2436a960bdfde9790526e458))
* **java:** optimize Spring Boot detection, runtimes, test keymap, and JDWP args ([2effaea](https://github.com/liubang/nvimrc/commit/2effaea7d13c900bf246d9407d522615df63f7c4))
* **lsp:** add rust-analyzer support ([de13d37](https://github.com/liubang/nvimrc/commit/de13d375e6edead0e5186878e82d879dd3ff8362))
* **lsp:** improve server coverage and safeguards ([0da117e](https://github.com/liubang/nvimrc/commit/0da117e5ca840a84906d4e4e6b0bbca8ad22c812))
* replace peek.nvim with folio.nvim ([38d4edb](https://github.com/liubang/nvimrc/commit/38d4edb66969eccefde83ee72414e75b95cd6ad6))
* **snacks:** add keymaps picker and git blame, soften blink.cmp rust fallback ([75d90bf](https://github.com/liubang/nvimrc/commit/75d90bfd3fdee72635d1ebbe3078f8aa70a30033))
* **snips:** add clang-format, stylua, clang-tidy, C++ attribute snippets ([97175ca](https://github.com/liubang/nvimrc/commit/97175cad0854f933e7d27e326bb24dd575c1a12b))
* **syntax:** add Ragel support ([334691a](https://github.com/liubang/nvimrc/commit/334691a1b8f1e02d929ea5007b103fc14a0684f0))
* **tla:** replace tla.nvim plugin with built-in TLA+ utilities ([f39664e](https://github.com/liubang/nvimrc/commit/f39664ebae5e89c062f1e833fff11b9cbf0e04a6))
* **ui:** add minimal toggleterm winbar, tabbed switching, and fix mini.pairs CR race ([a2dbae4](https://github.com/liubang/nvimrc/commit/a2dbae4f632554601c409cd5c93fe7d513c57984))
* **ux:** refine terminal exit, LaTeX workflow, visual code actions, and cleanup ([d093fa8](https://github.com/liubang/nvimrc/commit/d093fa8c0deba86c31b685c96abc947d101f3354))
* **venux:** change floating window border default from single to rounded ([f27b975](https://github.com/liubang/nvimrc/commit/f27b9750d375629362e9cbf470520f3bde68c087))


### Bug Fixes

* apply config review fixes and remove unused lemminx jars ([d6c5343](https://github.com/liubang/nvimrc/commit/d6c534386e740e6a45fde44d7fc16b43664c2d83))
* **autocmd:** replace deprecated vim.hl.on_yank with vim.hl.hl_op ([c987650](https://github.com/liubang/nvimrc/commit/c987650d989f5f8e6e36eba7dcae95b5832284ee))
* **ci:** build runtime image from official Neovim release ([0d5dc4e](https://github.com/liubang/nvimrc/commit/0d5dc4e427aaf4eabf38ecab2e4e2c50975d4529))
* **ci:** harden release and reproducibility checks ([14e13dc](https://github.com/liubang/nvimrc/commit/14e13dcebced1b09ca7ef1963c77aaced44c67d7))
* **ci:** remap JavaTestRunCurrentClass to &lt;leader&gt;jC and sync README keymaps ([0f429f7](https://github.com/liubang/nvimrc/commit/0f429f7bae5ca562326d13d4beda77dd290b2ff5))
* **ci:** sync README plugin list and restore folio.nvim lockfile entry ([96cd17c](https://github.com/liubang/nvimrc/commit/96cd17c2cbdff93b4f2170b49862cfcd54334b06))
* harden editor configuration ([8e440cb](https://github.com/liubang/nvimrc/commit/8e440cbb926973a19a38375cc91c7aee1c5e1db1))
* **java:** fall back to mise when JAVA_25_HOME is stale ([61abd34](https://github.com/liubang/nvimrc/commit/61abd34f5f38d1d62dc74dfc6009a79e9469c09a))
* **java:** pin jdtls to JAVA_25_HOME via jdk.path ([fe9e5ff](https://github.com/liubang/nvimrc/commit/fe9e5ff9b48dfe2fa68fff389b16bfe7acc70f30))
* **java:** return vim.NIL for void executeClientCommand on jdtls ([a0955c4](https://github.com/liubang/nvimrc/commit/a0955c4c5a58aaf8436e78b03e82c0acd15c46f8))
* **lsp:** replace deprecated Taplo with Tombi ([815d9d7](https://github.com/liubang/nvimrc/commit/815d9d793dba0a7cfe987687f801c5631f20d350))
* **mini.files:** fallback to cwd when buffer has no valid file path ([e3559ab](https://github.com/liubang/nvimrc/commit/e3559ab7c49c798b5d388c73820a3cea8210008f))
* modernize Neovim 0.12 configuration ([b4ff7b0](https://github.com/liubang/nvimrc/commit/b4ff7b08792b0f61aaad0e3382867dd56d707f98))
* repair silent LSP failures and clean up dead config ([09c1868](https://github.com/liubang/nvimrc/commit/09c1868ac8d7762e110f780f91afaf6c2bd799f1))
* resolve config audit issues and clean up legacy files ([ab9d115](https://github.com/liubang/nvimrc/commit/ab9d115efad5052836205f2f462bad668319fc4e))
* **snacks:** correct off-by-one in tasks.ini command parsing ([019ec02](https://github.com/liubang/nvimrc/commit/019ec021d5219490a2aef1b88c89cbfa701c9f50))
* **treesitter:** guard highlight startup on valid query and ensure bash/zsh parsers ([d98db97](https://github.com/liubang/nvimrc/commit/d98db97e48233f5f70ca395d6b9e151bb9adece8))


### Performance Improvements

* **java:** tune jdtls and spring-boot for large codebases ([abca5c7](https://github.com/liubang/nvimrc/commit/abca5c70efb053a131274c1db009a1066ab328d6))
* **lsp:** tune server configs, ruff/go formatting, and large-file guards ([bf2d467](https://github.com/liubang/nvimrc/commit/bf2d46735e757e145e3e44da5b48e2c60fb15ad7))
* optimize lualine hot path, disable showmatch, and scope color highlights ([0c4449a](https://github.com/liubang/nvimrc/commit/0c4449ae93f63f0b1803f94cd17d81b823b50864))
* tighten lazy-loading, add global LSP debounce, and upgrade to Neovim 0.13 ([a705dda](https://github.com/liubang/nvimrc/commit/a705ddad3c1cf8248b9943f4f311f19be9b69b88))

## [3.18.0](https://github.com/liubang/nvimrc/compare/v3.17.0...v3.18.0) (2026-06-14)


### Features

* **lsp:** add flux language server configuration ([b138200](https://github.com/liubang/nvimrc/commit/b13820086546ad988d4cc24e42e16bf262050d26))
* migrate from telescope.nvim to snacks.nvim ([61b2de8](https://github.com/liubang/nvimrc/commit/61b2de8f5b765a5bb55cfb82ab6a11862f44a8c2))
* **outline:** use Nerd Font icons consistent with blink.cmp style ([e50161e](https://github.com/liubang/nvimrc/commit/e50161e5df7f763d7690fa099497a14546e22cbe))
* **plugins:** replace markdown-preview.nvim with peek.nvim ([5e807e8](https://github.com/liubang/nvimrc/commit/5e807e86abbc0fdf9d6798b03abb79d94f6fc63d))
* **ui:** review fixes + multi_select test - Fix backspace detection in listbox/textbox search (code==128 -&gt; ch==\127/\x80kb) - Fix UTF-8 safe backspace in search pattern (sub -&gt; strcharpart) - Wrap event loops in pcall for context_menu/listbox/multi_select/textbox - Fix confirm VenuxConfirmHotkeyOn highlight (link ignores underline attr) - Add test_multi_select.lua with 6 test scenarios ([e538121](https://github.com/liubang/nvimrc/commit/e53812102afd2b3893a342598832d45da294cdf2))


### Bug Fixes

* address config review findings ([e0253ca](https://github.com/liubang/nvimrc/commit/e0253ca349fc5971afd84e1cd69034d453d274a2))
* clean generated files and harden plugin config ([44fdc8c](https://github.com/liubang/nvimrc/commit/44fdc8c0c984048dcb4596e5d1195cd881177702))
* **comment:** idempotent CopyRight with anchor-based header replacement ([5cf8284](https://github.com/liubang/nvimrc/commit/5cf8284eec07e24ed53d657d8fa815762ce6d825))
* **dashboard:** use percentage-based row for screen-adaptive positioning ([52d18df](https://github.com/liubang/nvimrc/commit/52d18df27fa299a76a2c252d9fe2a4903c76ea82))
* remove deprecated nil arg in vim.diagnostic.open_float and apply stylua formatting ([ac44818](https://github.com/liubang/nvimrc/commit/ac44818a23198e207bce26f5f3c6705b99968f79))
* **terminal:** unify terminal management — single toggleterm, no Terminal hijack ([dff9f98](https://github.com/liubang/nvimrc/commit/dff9f98a6987aee083d186b58b4db881e6d85308))
* **treesitter:** use win= for window-local fold options in set_fold ([b4f60b0](https://github.com/liubang/nvimrc/commit/b4f60b03327a71af5780df59b50d5c57f3bdc9a8))


### Performance Improvements

* fix performance and stability issues from code review ([8a1159d](https://github.com/liubang/nvimrc/commit/8a1159d342a197c27531e0a653bd063ceec7e4f4))
* modernize terminal workflow and lazy-load more plugins ([839a5e0](https://github.com/liubang/nvimrc/commit/839a5e009c952f5c75a29df639c59f615a2094d8))
* optimize c++ workflows for large codebases ([3d5fb13](https://github.com/liubang/nvimrc/commit/3d5fb130d3a8b1b3108548f04bcf4802c9cbd786))
* **treesitter:** improve large file protection and fold fallback ([de06ba7](https://github.com/liubang/nvimrc/commit/de06ba75f3cc5c2d7fadd9acf2d5f9ab34e95320))

## [3.17.0](https://github.com/liubang/nvimrc/compare/v3.16.0...v3.17.0) (2026-02-27)


### Features

* **barbecue:** remove barbecue ([8ba3856](https://github.com/liubang/nvimrc/commit/8ba385615375443b286e813a03dee7ce78c13f2b))
* **blink:** add blink ([74bf6e7](https://github.com/liubang/nvimrc/commit/74bf6e728408a4883f5dd49dfcf3cb86453f449b))
* **lsp:** update ([a97e6d1](https://github.com/liubang/nvimrc/commit/a97e6d1bc99fcaa6d758df9062023622104a9522))
* **lsp:** update ([782c667](https://github.com/liubang/nvimrc/commit/782c6677b4a14e502f8378f1889b9b4637f5a2d1))
* **lsp:** update ([3dc6bed](https://github.com/liubang/nvimrc/commit/3dc6bed74317b9cf5ceb5c54286523cf7af4959c))
* **lsp:** update ([0faab4a](https://github.com/liubang/nvimrc/commit/0faab4a89d5d0a1f503e8e24617abb5f319c8e2d))
* **pair:** disable auto pair in command mode ([06e5489](https://github.com/liubang/nvimrc/commit/06e5489c7e1ec9ada8277df5b67b445bcd33a5cd))
* **venn:** change keymap description ([322cc25](https://github.com/liubang/nvimrc/commit/322cc259da21a1f62ff876bc55577bb1a76dcb12))


### Bug Fixes

* **clangd:** remove deprecated flag ([f4ff48f](https://github.com/liubang/nvimrc/commit/f4ff48fa6bd721f9dd47aa5f4ab44a3fb5c824e2))
* **lsp:** fix nvim-java error ([b64a285](https://github.com/liubang/nvimrc/commit/b64a285da622657b7c3d59659787a31bb37f7341))
* **snip:** remove randomstr ([222d6a3](https://github.com/liubang/nvimrc/commit/222d6a398a645ca1178679bdf2a8aeaf1b3feda1))


### Performance Improvements

* blink.cmp set ignore_version_mismatch ([cdac86e](https://github.com/liubang/nvimrc/commit/cdac86e8ce714588e09749072de6553e76b263a6))
* **blink:** fix lsp snippet missing placeholder ([9a621be](https://github.com/liubang/nvimrc/commit/9a621beaa4f9656575e4f82637662f06cbd343fc))
* **changd:** change offset encoding to utf-16 ([a1e6508](https://github.com/liubang/nvimrc/commit/a1e6508edece3e28364d1344f73364b54f820ce0))
* **comment:** change c/cpp commentstring ([ed395fb](https://github.com/liubang/nvimrc/commit/ed395fbb242abc512e492f36e73c3611e4e82e0f))
* **jdtls:** update jdtls config ([c881944](https://github.com/liubang/nvimrc/commit/c881944c817aaf87e70dccba8adb35c35e5d50b0))
* **jdtls:** update jdtls version ([497cce7](https://github.com/liubang/nvimrc/commit/497cce7db8ac4e98cd06cfcba010c7388cec05c1))
* **lazy:** perf ([c2bbbf3](https://github.com/liubang/nvimrc/commit/c2bbbf3be2e1aa8c0cef93e7051487b62d4a0064))
* **lazy:** perf ([a11dcc3](https://github.com/liubang/nvimrc/commit/a11dcc319adb6d3a10aa53bb91d71789699600db))
* **lsp:** custom lsp config ([8c55443](https://github.com/liubang/nvimrc/commit/8c554433cdb0ad263a698e7552f108c70a335de9))
* **mini.files:** change config ([0030271](https://github.com/liubang/nvimrc/commit/00302716da267d2155f448b2fd74535c55f9cd5f))
* **mini.files:** change keymap ([9306477](https://github.com/liubang/nvimrc/commit/93064774fcf54add6ea2bf34642431d73dfc5d15))
* **mix:** some change ([cb4e704](https://github.com/liubang/nvimrc/commit/cb4e704f23ad53a891cbeb5119529d452525c13f))
* **noice:** disable noice ([e409f84](https://github.com/liubang/nvimrc/commit/e409f84c154c4184f5c063253c9b472ced904512))
* **plugin:** add some powerful plugins ([350920c](https://github.com/liubang/nvimrc/commit/350920c482f259985ab6408669c1e1cd60dd6a66))
* **plugin:** add some powerful plugins ([3939bd0](https://github.com/liubang/nvimrc/commit/3939bd0fd88b10ff159fa4e427e9d043bbe88a98))
* **plugin:** remove markdown render ([8dd3de9](https://github.com/liubang/nvimrc/commit/8dd3de9c748a3bb0ffc0b1ecc59c4c5849599513))
* **plugin:** replace vim-illuminate with mini.cursorword ([3026aa2](https://github.com/liubang/nvimrc/commit/3026aa28d3282828c4e8ce6c83df15be9923a644))
* **plugin:** small change ([2eb1476](https://github.com/liubang/nvimrc/commit/2eb1476a73deaf3755891af93096e6dcdde91b93))
* update clangd config ([6c6d7d5](https://github.com/liubang/nvimrc/commit/6c6d7d5f5ca9cc1b48849b77c502ec2c92ea0f14))
* vim.loop Use vim.uv instead ([69f7fa6](https://github.com/liubang/nvimrc/commit/69f7fa630e00c0b9efb3d9d93348ac9e35f7d184))

## [3.16.0](https://github.com/liubang/nvimrc/compare/v3.15.0...v3.16.0) (2025-03-02)


### Features

* **mini.files:** add mini.files ([ea6b560](https://github.com/liubang/nvimrc/commit/ea6b56018b6f079223fe41da3037623f66542b02))
* **mini.files:** use :w to save filesystem change ([f41aa0d](https://github.com/liubang/nvimrc/commit/f41aa0da347b1b2638aa85ded697c8667d209404))
* **oil:** add oil ([5d5d4a7](https://github.com/liubang/nvimrc/commit/5d5d4a74eded3cb83f82e6ff1024a7d204574785))


### Bug Fixes

* **guifont:** fix guifont config ([31c55b6](https://github.com/liubang/nvimrc/commit/31c55b62aad5de3fd75843c91e724ba007284a43))
* **markdown:** fix markdown-preview install ([99f38ca](https://github.com/liubang/nvimrc/commit/99f38ca44fc4ba69c3ecbf126b31a31904ba5f59))
* **workflows:** fix github action ([d458a9e](https://github.com/liubang/nvimrc/commit/d458a9eac9515ef905f6f6ad1e1e85ed2f91c8a7))


### Performance Improvements

* **bzl:** add bzl lsp config ([8584af6](https://github.com/liubang/nvimrc/commit/8584af664c06e84141e7217cd8b42670fc12762e))
* **gopls:** update gpols version to latest ([c62ecde](https://github.com/liubang/nvimrc/commit/c62ecde2f9bf6b03d8923ffd13482b5911c7fcab))
* **lsp:** python lsp ([9be261d](https://github.com/liubang/nvimrc/commit/9be261d7e1b6978a6a0204d5db62260d3fe62b8b))
* **mix:** some change ([7712a87](https://github.com/liubang/nvimrc/commit/7712a87e3a2cf0f95f596bc8dae245aa74ca7c1e))
* **ts:** disable treesitter in big file ([14c757a](https://github.com/liubang/nvimrc/commit/14c757a96ffce548fa81088574695e93985d43d5))

## [3.15.0](https://github.com/liubang/nvimrc/compare/v3.14.0...v3.15.0) (2024-10-05)


### Features

* **mini:** add mini files ([6ad5421](https://github.com/liubang/nvimrc/commit/6ad5421c7a94d48dfdf294e957cd46e19177aa43))
* **misc:** add file header command ([beb7cbd](https://github.com/liubang/nvimrc/commit/beb7cbddc72a121ceebe5ab13715d1653fe6045f))
* **tla:** support tla ([f302a68](https://github.com/liubang/nvimrc/commit/f302a6828c3988997d14c6ccf49fcdb10e5b09d3))


### Bug Fixes

* **snip:** fix wrong snip name ([d70a8a8](https://github.com/liubang/nvimrc/commit/d70a8a81782b1dabeb38659dce26c80659d631e3))
* **tla:** fix tla do not execute setup ([cf5d331](https://github.com/liubang/nvimrc/commit/cf5d331094ef467fdef34541011fca88fada03c2))


### Performance Improvements

* **doc:** update neovim version ([a648793](https://github.com/liubang/nvimrc/commit/a64879317c20be6c451dac4ab3052ea66e8619ac))
* **java:** update nvim-java ([66fe4aa](https://github.com/liubang/nvimrc/commit/66fe4aa37a9d0f902b0fe37fe881b6e62d400cf7))
* **snip:** add cpp snip ([63356da](https://github.com/liubang/nvimrc/commit/63356da26f65f80ab040bcfa8f8a8c2e4dd6991d))
* **tla:** update tla plugins ([585f326](https://github.com/liubang/nvimrc/commit/585f326c2f2f9c487af2f137671f74fc8ed6b1aa))

## [3.14.0](https://github.com/liubang/nvimrc/compare/v3.13.2...v3.14.0) (2024-07-07)


### Features

* **bazel:** bazel telescope extension support bzlmod ([14d366e](https://github.com/liubang/nvimrc/commit/14d366e561396a1a715c9fc02a6d704a5375eceb))


### Bug Fixes

* **gitsigns:** remove yadm ([620754b](https://github.com/liubang/nvimrc/commit/620754bf34bfd17f3d409c41d90e062e20a6f6ea))
* **venn:** do not clear all buffer mapping ([a359c81](https://github.com/liubang/nvimrc/commit/a359c8105467dc19e60affd0143e48d5af33beba))
* **venn:** fix duplicate key mapping ([0d3a88c](https://github.com/liubang/nvimrc/commit/0d3a88c44edf7838c641e9c78d57190745f10000))


### Performance Improvements

* **cmp:** disable menu to avoid unnecessary space ([392f258](https://github.com/liubang/nvimrc/commit/392f258f8c592dce8281db147cfbec35dffcc969))
* **fillchars:** custom fillchars ([3625945](https://github.com/liubang/nvimrc/commit/36259457204ced3aba3b9ce3082c7621f2b1eb23))
* **flash:** disable char mode ([544c442](https://github.com/liubang/nvimrc/commit/544c44262dc124f64f218d0b66ddac74a5429ee9))
* **lsp:** add xml ls ([239f479](https://github.com/liubang/nvimrc/commit/239f47954a74268c245cf33405300c63c6e7b41c))
* **lsp:** use JAVA_HOME env ([03dd45d](https://github.com/liubang/nvimrc/commit/03dd45db923e174978197d66a3032738cfc20f62))
* **misc:** do some changes ([469e93e](https://github.com/liubang/nvimrc/commit/469e93e1772befbc701eac90e4b039f249b921df))
* **misc:** do some changes ([28b8535](https://github.com/liubang/nvimrc/commit/28b853565cfe5ef78d4906cabd87453ac959cbd4))
* **opt:** set mouse = v ([77d8442](https://github.com/liubang/nvimrc/commit/77d844206314ece1a5ff1fcc7876aef0d7c65ec6))
* **plugin:** add telescope-live-grep-args ([6472391](https://github.com/liubang/nvimrc/commit/6472391da619fdec9065eca52ba102f601a2d181))
* **plugin:** update flash and lualine config ([027e4ad](https://github.com/liubang/nvimrc/commit/027e4ad179332faec07ee8c3b7697c233664eb12))

## [3.13.2](https://github.com/liubang/nvimrc/compare/v3.13.1...v3.13.2) (2024-05-17)


### Performance Improvements

* **colorscheme:** use catppuccin ([07d7ec8](https://github.com/liubang/nvimrc/commit/07d7ec8fbe1edbdc36c49b0c3bdac6e1f239e0c6))
* **colorscheme:** use gruvbox ([e519a33](https://github.com/liubang/nvimrc/commit/e519a337334e10ad4cc83f5cff88dde794799b6d))
* **doc:** update neovim version ([fe65a60](https://github.com/liubang/nvimrc/commit/fe65a60092e30f2f21ee7bf9aab1bd85e7a078ca))
* **format:** format code ([88920ec](https://github.com/liubang/nvimrc/commit/88920ec12ab74daab5f282d6fc4339ed68feafb2))
* **git:** remove github proxy ([17678db](https://github.com/liubang/nvimrc/commit/17678dba5c4e743d81be06b9b7d22414b8a76dc0))
* **git:** use github proxy ([437ca49](https://github.com/liubang/nvimrc/commit/437ca49c83934e912be64f49615b23955b4d30bd))
* **git:** use github proxy ([55307af](https://github.com/liubang/nvimrc/commit/55307af91c690965fbc8051cce51b7093427b578))
* **java:** add nvim-java ([772937a](https://github.com/liubang/nvimrc/commit/772937a2fdeb046c6e8fecc44d942e128f1cef2c))
* **misc:** update ([44e5d36](https://github.com/liubang/nvimrc/commit/44e5d362d18055405ad3f1e6cab2c2236e07b7cc))

## [3.13.1](https://github.com/liubang/nvimrc/compare/v3.13.0...v3.13.1) (2024-03-22)


### Bug Fixes

* **bootstrap:** Bootstrapping fails to load ([d7024e9](https://github.com/liubang/nvimrc/commit/d7024e9d049cf75dfe0876494da1bb6d4bae2bbb))


### Performance Improvements

* **alpha-nvim:** change dashboard text ([b6ad59f](https://github.com/liubang/nvimrc/commit/b6ad59f18be6e6b8fc1a43ad3489a8e4c82c62df))
* **bufferline:** add key map ([a9a43df](https://github.com/liubang/nvimrc/commit/a9a43dff6ad9d797fb8d90d62517be53196a133a))
* **icon:** fix icon ([9a59e27](https://github.com/liubang/nvimrc/commit/9a59e27db8b0c0cd5f6847b2f1fa8673a00d5d32))
* **null-ls:** Deprecating builtins ([a89faba](https://github.com/liubang/nvimrc/commit/a89faba1081b0d3ea9d79f2e460570086f554fc6))

## [3.13.0](https://github.com/liubang/nvimrc/compare/v3.12.0...v3.13.0) (2023-12-09)


### Features

* **flash.nvim:** add flash.nvim ([5487410](https://github.com/liubang/nvimrc/commit/54874104f4c8a1733aa903274c30021623a7d326))
* **flash.nvim:** disable flit mode ([cef50a2](https://github.com/liubang/nvimrc/commit/cef50a255498d175d648aca6de8918a1ad9b815b))
* **vim-repeat:** remove vim-repeat ([0e1ba0f](https://github.com/liubang/nvimrc/commit/0e1ba0fe6e4446da769612423793b9557103d0d5))


### Bug Fixes

* **lsp:** fix lsp keymap ([fd288d8](https://github.com/liubang/nvimrc/commit/fd288d864a77ff440a3ee8c8a7f472fd99b43668))
* **lsp:** removed vim.lsp.get_clients function ([f1e3c16](https://github.com/liubang/nvimrc/commit/f1e3c168b2d66d3932feecbafab3b5b656c072a1))
* **lsp:** removed vim.lsp.get_clients function ([f2597b8](https://github.com/liubang/nvimrc/commit/f2597b880eda2d007f60088034a71fa3bf31acd2))
* **treesitter:** sometimes error ([5386829](https://github.com/liubang/nvimrc/commit/5386829a047d0b7a691cbe4d29cbc224d1fe23f6))


### Performance Improvements

* **fidget:** upgrade to latest version ([71a9b4f](https://github.com/liubang/nvimrc/commit/71a9b4f85efa31d6d2c30264bd9173fdee548065))
* **flash.nvim:** set trigger key ([207356f](https://github.com/liubang/nvimrc/commit/207356fabfc27ee9fe11df9e6246a355b7228bab))
* **icon:** update icons ([a3e3bdd](https://github.com/liubang/nvimrc/commit/a3e3bdd0438ee9f62a7ad824337ab196b74f33b9))
* **lsp:** update ([a3083ac](https://github.com/liubang/nvimrc/commit/a3083ac6fd57d888878c47dcd48b01674dabd1a4))
* **luasnip:** fix snip ([66b0050](https://github.com/liubang/nvimrc/commit/66b0050a8885918e43449f4b6b2daa3353f41b55))
* **mix:** some opts ([d18eb8a](https://github.com/liubang/nvimrc/commit/d18eb8a9b987e47cd9c1c3bba10921c13ddfcc05))
* **mix:** some opts ([3a63077](https://github.com/liubang/nvimrc/commit/3a63077d9ba8e4b01fa50305d06ca0f1b2182fcc))
* **mix:** some opts ([6e99363](https://github.com/liubang/nvimrc/commit/6e99363a09b7aa52e16373dad5e2c6ecea4ace35))
* **mix:** some opts ([394191c](https://github.com/liubang/nvimrc/commit/394191c82f09f5fefb803740eda06fd0554c73e0))
* **mix:** some opts ([893beac](https://github.com/liubang/nvimrc/commit/893beacd432f690d24ae81c2bd552f10b5bf553d))
* **mix:** some opts ([ed72f58](https://github.com/liubang/nvimrc/commit/ed72f5831b575c74439d48ad15da8e4da1613ec5))
* **nvim-tree:** disable auto_reload_on_write ([4d5e366](https://github.com/liubang/nvimrc/commit/4d5e366c8f19656d68447eff43d440c99bb5f05b))
* **nvim-tree:** disable sync_root_with_cwd ([5b42232](https://github.com/liubang/nvimrc/commit/5b42232e16ff16ee0acd6cf20501381676913c72))
* **nvim-tree:** use prefer_startup_root ([d42d64e](https://github.com/liubang/nvimrc/commit/d42d64e6d454f7826209158bfd09fa6460c3b672))
* **treesitter:** remove jsonc ([becf7f8](https://github.com/liubang/nvimrc/commit/becf7f8a9de1f930c238ad8d6a54e3489a25e6dd))

## [3.12.0](https://github.com/liubang/nvimrc/compare/v3.11.3...v3.12.0) (2023-10-25)


### Features

* **diffview:** add diffview plugin ([2651a3a](https://github.com/liubang/nvimrc/commit/2651a3a4a7f8d884a5715c2287f5384b59ddf550))
* **format:** change format style ([fe616c3](https://github.com/liubang/nvimrc/commit/fe616c3d6e5ef8248a837e0f88e5f8f4fcadab56))
* **format:** change format style ([0b14933](https://github.com/liubang/nvimrc/commit/0b14933aad71c8fc9838284de2512899e914410d))
* **format:** change format style ([2bd4aad](https://github.com/liubang/nvimrc/commit/2bd4aad963c9210a33d5b431090ccaf503094c9e))
* **null-ls:** use none-ls instead of null-ls ([c3b94af](https://github.com/liubang/nvimrc/commit/c3b94aff2f8470fc5e38e930d0e0328951fdc36a))


### Bug Fixes

* **LuaSnip:** add friendly-snippets ([13d8126](https://github.com/liubang/nvimrc/commit/13d812683142c721cd123079b7c3a2167611a63c))


### Performance Improvements

* **dap:** disable the DAP plugin because it's hardly ever used ([f575a43](https://github.com/liubang/nvimrc/commit/f575a432c8b15756b4d0e78283034d67ae2c30a0))
* **lazy:** update lazy config ([8423282](https://github.com/liubang/nvimrc/commit/8423282fb5dbb74a87b12c7d9915e8f02a290d74))
* **lsp:** add range formatting keymap ([1f9eb01](https://github.com/liubang/nvimrc/commit/1f9eb01752b47d987f6bb7a859ee85c4fd36972c))
* **lsp:** add thriftls and change pyright config ([ac2917f](https://github.com/liubang/nvimrc/commit/ac2917fa169431300d6dc042e101eb4f48b59413))
* **lsp:** automatic formatting for go ([064ed3f](https://github.com/liubang/nvimrc/commit/064ed3f6a7268ca7547226abf6d812c80e80a113))
* **lsp:** disable auto format for bzl ([a0b3f32](https://github.com/liubang/nvimrc/commit/a0b3f32bbe9ae145c45c046bbf7fe4f2903f5e52))
* **luasnip:** change tab keymap ([a43329e](https://github.com/liubang/nvimrc/commit/a43329ee4233b34beea6e274222d06c6d3a5bf6a))
* **opt:** change formatoption ([6d91b90](https://github.com/liubang/nvimrc/commit/6d91b901cf47904e64be89591e48d72f901aec92))

## [3.11.3](https://github.com/liubang/nvimrc/compare/v3.11.2...v3.11.3) (2023-09-06)


### Bug Fixes

* **treesitter:** deprecated treesitter api ([656eb71](https://github.com/liubang/nvimrc/commit/656eb71af97050156a1f458c5e9c09ba833ed426))


### Performance Improvements

* **bufferline.nvim:** update config ([bbe94a6](https://github.com/liubang/nvimrc/commit/bbe94a655a4894df25f588161230abc15bd8fb69))
* **clangd:** update clangd config ([7e74cb2](https://github.com/liubang/nvimrc/commit/7e74cb24c3ac81f99f10a280a17975532f22988a))
* **clangd:** update clangd config ([3fc3514](https://github.com/liubang/nvimrc/commit/3fc35142d7973cab6971c272cfba635e15316d6f))
* **cmp.nvim:** less is more ([a817502](https://github.com/liubang/nvimrc/commit/a817502b11fdacc82cf1d05a83fd1552e46cf1b2))
* **cmp.nvim:** update cmp config ([ebcdb1c](https://github.com/liubang/nvimrc/commit/ebcdb1c73fe8bfaf33c130cf3572ea71bd2cc4bb))
* **cmp.nvim:** update cmp config ([d5f6385](https://github.com/liubang/nvimrc/commit/d5f6385fc583c77388648e5f84e24b97cc3bb5b7))
* **cmp.nvim:** update cmp config ([88b68c9](https://github.com/liubang/nvimrc/commit/88b68c9892ede16acc16346835d0b3a0bb32cd69))
* **cmp:** update cmp config ([cbb0bf5](https://github.com/liubang/nvimrc/commit/cbb0bf5cdee72772651f2b8428f65d92083e2050))
* **hl:** add modern c/cpp syntax highlight ([7c415f5](https://github.com/liubang/nvimrc/commit/7c415f5036ba96ea896bda7f7d8915fe43ba59ef))
* **icons:** update some icons ([f865c65](https://github.com/liubang/nvimrc/commit/f865c652863c21e7c95044cb3cfa415ed9b793ca))
* **lsp:** disable semantic tokens ([82e96d0](https://github.com/liubang/nvimrc/commit/82e96d029d837410bebb1b76c4451d888b256952))
* **lsp:** disable semantic tokens for clangd ([dccb4c7](https://github.com/liubang/nvimrc/commit/dccb4c7923f5f110987515946723161fbd3d90be))
* **lsp:** update lsp config ([8f59d82](https://github.com/liubang/nvimrc/commit/8f59d820dd74c00188a0b6b16655b80eeb7f9b4b))
* **misc:** some changes ([b2fb47e](https://github.com/liubang/nvimrc/commit/b2fb47e4f980c6fbcd1314f2e940cfdd0519388b))
* **misc:** some changes ([542bb84](https://github.com/liubang/nvimrc/commit/542bb84306308cd8d0b5ed27295f5f02b5e04763))
* **mix:** less is more ([ab4fe62](https://github.com/liubang/nvimrc/commit/ab4fe62f75402837ae37c80f02e9dd8ae14ecd52))
* **mix:** less is more ([8c3273e](https://github.com/liubang/nvimrc/commit/8c3273e88ff9f3e1c0a5bfe50cb6a7fef6e42b43))
* **neo-tree:** disable default mapping ([62e1584](https://github.com/liubang/nvimrc/commit/62e158427add4aec5334933a697b081d81eb33e5))
* **neo-tree:** upgrade to v3.x ([8b389ec](https://github.com/liubang/nvimrc/commit/8b389ecb6efe9fdb30c691f5aece48dbc0b822c8))
* **neo-tree:** upgrade to v3.x ([f9896b2](https://github.com/liubang/nvimrc/commit/f9896b29bf5fd00fc14c3c97c55b4ff5af2934b4))
* **pairs:** use mini.pairs ([9b3d7e6](https://github.com/liubang/nvimrc/commit/9b3d7e6567c0d55b9d4b7df58eb8df350c59182e))
* **syntax:** add go syntax ([5915d71](https://github.com/liubang/nvimrc/commit/5915d71c2a8815d7759eb29d5b8990daaeced10c))
* **syntax:** add yacc and lex syntax ([5eda8e1](https://github.com/liubang/nvimrc/commit/5eda8e1db1725661952191006c326537af8417f9))
* **theme:** use gruvbox-material-light-hard ([a29bc67](https://github.com/liubang/nvimrc/commit/a29bc6795c7dcb0562c9adf31b27a02bfe4fb121))

## [3.11.2](https://github.com/liubang/nvimrc/compare/v3.11.1...v3.11.2) (2023-06-03)


### Bug Fixes

* **ions:** fix nerd font icons ([9c67b6a](https://github.com/liubang/nvimrc/commit/9c67b6a023e5812fa15a7bb605d90b7605b08212))


### Performance Improvements

* **autocmd:** add support for detecting .clangd and .clang-format file types ([16fb2b8](https://github.com/liubang/nvimrc/commit/16fb2b84b87cc02b734e61b87d986c49568bed0a))
* **illuminate:** on large files &gt;2000 lines, enable lsp references only ([18c0ed8](https://github.com/liubang/nvimrc/commit/18c0ed838b2911a323950836e7106aa666ceb08a))
* **lsp:** disable buf lsp ([1ae7ece](https://github.com/liubang/nvimrc/commit/1ae7ececfc95c3d18e7815cdf2099ea950d4fdc1))
* **lsp:** some small changes ([8034bf7](https://github.com/liubang/nvimrc/commit/8034bf7fb9d0c6fbc50dee31ff6bf26137b9d77e))
* **plugins:** add venn.nvim and sort.nvim ([bc07d30](https://github.com/liubang/nvimrc/commit/bc07d309cf3d1e994b6927dfc6582bd21be878c8))
* **plugins:** remove asyncrun.extra ([138b75b](https://github.com/liubang/nvimrc/commit/138b75b80a1d9934d118ad5a092b1712cfeb8058))
* **theme:** disable italic comment ([abf8d4f](https://github.com/liubang/nvimrc/commit/abf8d4f612e86f82756755566f964e22d2cf3f6f))
* **venn.nvim:** update venn.nvim config ([4fb8800](https://github.com/liubang/nvimrc/commit/4fb8800817ba0742958984fb084c7d80e49f9fac))

## [3.11.1](https://github.com/liubang/nvimrc/compare/v3.11.0...v3.11.1) (2023-05-21)


### Bug Fixes

* **clangd:** remove malloc-trim option ([c959103](https://github.com/liubang/nvimrc/commit/c959103df8bf9b1a2f55189120c6f23cd130930a))
* **ions:** fix nerd font icons ([549f717](https://github.com/liubang/nvimrc/commit/549f717876c1abdc31e3a692ec96564ae29ba293))
* **ions:** fix nerd font icons ([08e16aa](https://github.com/liubang/nvimrc/commit/08e16aac0f194e5c95e069558210d221a1631a36))
* **null-ls:** fix null-ls ([f9bbd04](https://github.com/liubang/nvimrc/commit/f9bbd04e5643b5ebc5e457a934249eca89c1cd7d))


### Performance Improvements

* **clangd:** get driver list ([43b4e67](https://github.com/liubang/nvimrc/commit/43b4e67f2cf0bd2ef51c35fd1e7d10c86aaec359))
* **health:** fix deprecated functions ([a63d3c6](https://github.com/liubang/nvimrc/commit/a63d3c6011c67f5d82cf5fa2430311536a0ede2a))

## [3.11.0](https://github.com/liubang/nvimrc/compare/v3.10.2...v3.11.0) (2023-05-13)


### Features

* **plugins:** improve performance ([be2f5ca](https://github.com/liubang/nvimrc/commit/be2f5cacdcf03dc4486c1972aa52061a1059a66a))


### Performance Improvements

* **lazy:** disable file change detection ([cc8588f](https://github.com/liubang/nvimrc/commit/cc8588f8a43b2fe0973b48a278dcec5ced315279))
* **mason:** updates registry contents ([993b71a](https://github.com/liubang/nvimrc/commit/993b71ad7a3c4e49542672ca4999710578a1f19f))
* **mini.lua:** remove mini.ai keys config ([d5221a4](https://github.com/liubang/nvimrc/commit/d5221a48617b4d81431413845ba7ccddd5745061))
* **nvim-cmp:** don't use tab to select cmp item ([0da1ee2](https://github.com/liubang/nvimrc/commit/0da1ee2ab625dca81c41e9ab56264529e133f505))
* **nvim-spectre:** nvim-spectre repo rename ([05029f5](https://github.com/liubang/nvimrc/commit/05029f5f915d0170f2e9449affb186571056e5dc))
* **nvim-treesitter:** use HEAD for nvim-treesitter ([0bf4d24](https://github.com/liubang/nvimrc/commit/0bf4d249cccba63c6d5c8ce11933482e00d81ec5))
* **plugins:** reduce configuration files to shorten startup time ([73d3cd7](https://github.com/liubang/nvimrc/commit/73d3cd71a1356e17b4affb600e6977eea2aa53cf))
* **plugins:** reduce configuration files to shorten startup time ([8f6d64b](https://github.com/liubang/nvimrc/commit/8f6d64bc0b2b2e83f443149e53d06f5706efa735))
* **telescope.nvim:** use HEAD for telescope ([340f392](https://github.com/liubang/nvimrc/commit/340f3927eacf10893dec80adb32a5588ed42868b))

## [3.10.2](https://github.com/liubang/nvimrc/compare/v3.10.1...v3.10.2) (2023-04-21)


### Bug Fixes

* **bufferline:** deprecate show_buffer_default_icon ([1fd19b5](https://github.com/liubang/nvimrc/commit/1fd19b54d937f8851929a452a9544122e130d6db))
* **luasnip:** update_events ([bdde730](https://github.com/liubang/nvimrc/commit/bdde730fb7c3db456ff9216de40e8c64267ad8d6))


### Performance Improvements

* **cmp:** some modifications ([aef9fdd](https://github.com/liubang/nvimrc/commit/aef9fdda08f09e88a726adf4045f561f8497caff))
* **lazy:** some updates ([b4bab61](https://github.com/liubang/nvimrc/commit/b4bab61cc3bf7185713edafdd7ac9f4769f3a296))
* **luasnip:** add latex snippets ([2f1878e](https://github.com/liubang/nvimrc/commit/2f1878efd8188d4e9cda761dd9337d62276c3e3a))
* **luasnip:** add python snippets ([d5fba54](https://github.com/liubang/nvimrc/commit/d5fba542763834e73cb014ee14faf6060e75ccb3))
* **luasnip:** add rust and python snippets ([d683585](https://github.com/liubang/nvimrc/commit/d68358513ab19540b21213b5617608475bdb3cd1))

## [3.10.1](https://github.com/liubang/nvimrc/compare/v3.10.0...v3.10.1) (2023-04-12)


### Bug Fixes

* **navic:** fix nvim-navic ([fef1e9c](https://github.com/liubang/nvimrc/commit/fef1e9c0bd9368e9254c09c00730b35f7e4b6155))

## [3.10.0](https://github.com/liubang/nvimrc/compare/v3.9.1...v3.10.0) (2023-04-08)


### Features

* **doc:** upgrade neovim version to 0.9.0 ([04ca3fe](https://github.com/liubang/nvimrc/commit/04ca3fe74ae37d9c2e2b5be92eeb421e36462b1c))
* **neo-tree:** add neo-tree ([2e58b45](https://github.com/liubang/nvimrc/commit/2e58b45cb7aabafccc7b21fad096eb664c769ad8))


### Performance Improvements

* **neo-tree:** add a file and immediately open as a buffer ([8309f1f](https://github.com/liubang/nvimrc/commit/8309f1fb18d07c3af146bffa8229d9bfbf21297d))
* **neo-tree:** hide only by names ([1467d66](https://github.com/liubang/nvimrc/commit/1467d669f0d741694bb9c7ac0998d3d86abb9c71))
* **plugins:** update some plugins config ([d5e437a](https://github.com/liubang/nvimrc/commit/d5e437acaa463e6b28761915c349fe046b9a8995))

## [3.9.1](https://github.com/liubang/nvimrc/compare/v3.9.0...v3.9.1) (2023-04-01)


### Bug Fixes

* **customs-telescope-extensions:** fix bazel and tasks telescope extension ([5967cc1](https://github.com/liubang/nvimrc/commit/5967cc14e5769b2c62e06bbd9574994ecac316bc))


### Performance Improvements

* **bazel:** update bazel telescope extension ([69ae29f](https://github.com/liubang/nvimrc/commit/69ae29f3bc928f3260f181d5f13c7068ab3c05b7))
* **cmp:** remove custom sorting ([c9b1146](https://github.com/liubang/nvimrc/commit/c9b1146e854d922d8b1dde68aea63b4ae3715a47))
* **dap:** optimize dap configs ([a87bb50](https://github.com/liubang/nvimrc/commit/a87bb50a2114f0dbe931ffe9b0eeb16207c1db1d))
* **gomodifytag:** update gomodifytag commands ([2aa0cf5](https://github.com/liubang/nvimrc/commit/2aa0cf57c5e8b8e70e4def9b4a73fad69e121e49))
* **latex:** using skim on macos to preview ([0f3dc18](https://github.com/liubang/nvimrc/commit/0f3dc188444afc7821e1d6bdf357aee39abd943f))
* **mix:** some improvements ([2ef939f](https://github.com/liubang/nvimrc/commit/2ef939f08ddc79eb23a180aa799129c1968112bd))
* **mix:** some improvements ([b84a517](https://github.com/liubang/nvimrc/commit/b84a5170e7725d1619f2425e93b14d8b687d79af))
* **plugins:** update some plugins config ([616cf2b](https://github.com/liubang/nvimrc/commit/616cf2b5830c79000e317ff91abb90dd71dcfd28))
* **plugins:** upgrade plugins ([af90bd5](https://github.com/liubang/nvimrc/commit/af90bd55a458a94ab79c4bb698aca68244a2206b))
* **texlab:** support preview ([4d935f2](https://github.com/liubang/nvimrc/commit/4d935f2cb7ab92fbd7c9d43e58cec0ad2cb7ea3d))
* **texlab:** update build args ([1aa663a](https://github.com/liubang/nvimrc/commit/1aa663a59ce90ab4c340b328fca7a1b19b8aea21))
* **texlab:** use null-ls formatting instead ([5af7a9c](https://github.com/liubang/nvimrc/commit/5af7a9c940a0b235f943e7f4c877dffe071113bc))
* **texlab:** use xelatex ([9061a3e](https://github.com/liubang/nvimrc/commit/9061a3e09453f5adbb0a6250f7d02ef70451ce48))

## [3.9.0](https://github.com/liubang/nvimrc/compare/v3.8.0...v3.9.0) (2023-02-18)


### Features

* **dap:** add codelldb adapter for cpp and rust ([7a55b21](https://github.com/liubang/nvimrc/commit/7a55b2116778f3df66e086248012808e435ff9af))
* **dap:** add nvim-dap ([f1447d3](https://github.com/liubang/nvimrc/commit/f1447d3d819b6b4ffe41f2b6b7a89759c20a5669))
* **dap:** add nvim-dap ([a8a0633](https://github.com/liubang/nvimrc/commit/a8a063390e029dbbeca39694c84b47fb067d7c8e))
* **icon:** use codicons ([6de492d](https://github.com/liubang/nvimrc/commit/6de492d5202128d9e1bd1f6c511774c72160acc7))
* **jdtls:** add jdtls ([6dbce3f](https://github.com/liubang/nvimrc/commit/6dbce3f32743cb147ae6589654bc503468f1c82b))
* **snip:** add java snip ([324de72](https://github.com/liubang/nvimrc/commit/324de726118c3280d26936c8bfdd8aa061832c0e))


### Bug Fixes

* **lsp:** sumneko_lua is deprecated, use lua_ls instead ([bd04909](https://github.com/liubang/nvimrc/commit/bd049098d8aeda7d9d52f8845ad3ce907c357f46))
* **plugins:** lazy-loading on BufReadPre or BufReadPost, should also use BufNewFile ([367b470](https://github.com/liubang/nvimrc/commit/367b4704e9eb26940d421689d102608f544cbe9c))


### Performance Improvements

* **plugins:** upgrade plugins ([4121216](https://github.com/liubang/nvimrc/commit/4121216e2add56f34d70d4f2614577ea566954c2))
* **tsserver:** add typescript.nvim ([12cc81d](https://github.com/liubang/nvimrc/commit/12cc81d0dc980547e64be64d9c7676128660f069))

## [3.8.0](https://github.com/liubang/nvimrc/compare/v3.7.3...v3.8.0) (2023-02-04)


### Features

* **ci:** upgrade neovim to 0.8.3 ([8f955d6](https://github.com/liubang/nvimrc/commit/8f955d6f98bc10577af7717928283f8d42aac39e))


### Bug Fixes

* **markdown-preview:** fix enabled function ([58c9841](https://github.com/liubang/nvimrc/commit/58c9841c56bad45b0c9cfd2c606a90b39fe92d3f))
* **nvim-tree:** deprecate open_on_setup.* options ([9839012](https://github.com/liubang/nvimrc/commit/983901269da434b55694ebf1fc32e4d71184a52c))


### Performance Improvements

* **markdown-preview:** add peek.nvim ([a4f1fa6](https://github.com/liubang/nvimrc/commit/a4f1fa6446547dd8984287c2f6a45f5f11a9755f))
* **plugins:** upgrade plugins ([491ad47](https://github.com/liubang/nvimrc/commit/491ad47129e25abff588877536f833032078f530))

## [3.7.3](https://github.com/liubang/nvimrc/compare/v3.7.2...v3.7.3) (2023-01-25)


### Performance Improvements

* **hop:** update keymaps of hop ([5f19fa4](https://github.com/liubang/nvimrc/commit/5f19fa413d3ffcc8e92a34657e1b025598871397))
* **keymap:** some useful keymaps ([5c0ed9a](https://github.com/liubang/nvimrc/commit/5c0ed9a22e2d34d441ba1852dbcf50016b44a1ab))
* **plugins:** upgrade plugins ([02886db](https://github.com/liubang/nvimrc/commit/02886db7e1ce89bbeb71e20d0368e87288c73180))
* **plugins:** upgrade plugins and some trivial optimizations ([7324bf4](https://github.com/liubang/nvimrc/commit/7324bf4e9f1b1beac7e9a9ee107906db925bf6a5))
* **plugins:** upgrade plugins and some trivial optimizations ([a44daf8](https://github.com/liubang/nvimrc/commit/a44daf84783fee2ca3d464c0c5ce4e060c983ba2))

## [3.7.2](https://github.com/liubang/nvimrc/compare/v3.7.1...v3.7.2) (2023-01-19)


### Bug Fixes

* **ci:** fix build_neovim ([940ff2a](https://github.com/liubang/nvimrc/commit/940ff2a03ed80a6d70337e61e5ab2410af24b45f))


### Performance Improvements

* **docker:** optimize docker image construction process ([21e8782](https://github.com/liubang/nvimrc/commit/21e878268e15a2df0ff336322b367dbcc1c801d8))

## [3.7.1](https://github.com/liubang/nvimrc/compare/v3.7.0...v3.7.1) (2023-01-19)


### Bug Fixes

* **ci:** build multi-architecture docker image ([fc0a319](https://github.com/liubang/nvimrc/commit/fc0a319713149482c62f56de43cbb6047c320248))

## [3.7.0](https://github.com/liubang/nvimrc/compare/v3.6.0...v3.7.0) (2023-01-19)


### Features

* **ci:** build multi-architecture docker image ([7a88bef](https://github.com/liubang/nvimrc/commit/7a88bef4f9cf6257789ca1a5fff13243c224742b))

## [3.6.0](https://github.com/liubang/nvimrc/compare/v3.5.0...v3.6.0) (2023-01-18)


### Features

* **ci:** push docker image with latest tag ([6ef1a8c](https://github.com/liubang/nvimrc/commit/6ef1a8c2184fbbe66da4d1c95197c804f0389cb3))
* **doc:** automatically update readme file ([67c21d4](https://github.com/liubang/nvimrc/commit/67c21d4ebe913842f9de79fd25796eedeeb7a601))
* **doc:** perfect keymap description and generate keymaps section in README.md ([9dd3f9e](https://github.com/liubang/nvimrc/commit/9dd3f9e741c6dd324d0431a568b4a11a31baa17b))
* **keymaps:** use lazy keys to manage plugins keymaps ([c8879b5](https://github.com/liubang/nvimrc/commit/c8879b553be799ebce4a797ec918e3fd5ed60253))
* **plugins:** add neogen ([9d7f94e](https://github.com/liubang/nvimrc/commit/9d7f94e9376ab8b9f2bb624e7bf16376242ae21f))
* **treesitter:** add tsx ([8da93f2](https://github.com/liubang/nvimrc/commit/8da93f2d932168a2fa6b563707084ff46e611524))

## [3.5.0](https://github.com/liubang/nvimrc/compare/v3.4.0...v3.5.0) (2023-01-14)


### Features

* **php:** add lsp formatting keymap for php ([702f9a2](https://github.com/liubang/nvimrc/commit/702f9a27911f57f6f2cac9d57b82654a54c5bb05))


### Bug Fixes

* **bufferline:** load bufferline on VeryLazy event ([d79ff21](https://github.com/liubang/nvimrc/commit/d79ff212f4f05d7c941d07c8f5a38528d12c1b25))


### Performance Improvements

* **neodev:** enable experimental pathStrict setting for better sumneko performance ([4674356](https://github.com/liubang/nvimrc/commit/467435650b3731d35a8572ec4588f1347fa20586))

## [3.4.0](https://github.com/liubang/nvimrc/compare/v3.3.0...v3.4.0) (2023-01-07)


### Features

* **ci:** automatically build Docker image when a new version is released ([e8428ec](https://github.com/liubang/nvimrc/commit/e8428ec7b4c6c8d6505ec0b9b3c9da9dcbcea5f4))

## [3.3.0](https://github.com/liubang/nvimrc/compare/3.2.0...v3.3.0) (2023-01-06)


### Features

* **autocmd:** automatically jump to the last place you’ve visited in a file before exiting ([280dc8f](https://github.com/liubang/nvimrc/commit/280dc8f75bd8d32a9510a05c724a744fc14f20d3))
* **comment:** set rust commentstring ([4ba04bb](https://github.com/liubang/nvimrc/commit/4ba04bbc09686a6c7e116d0eab077561a712df97))
* **lsp:** add vue lsp config ([3b75f34](https://github.com/liubang/nvimrc/commit/3b75f34de6ebf12cdb64ea192baec4f469740716))
* **wilder:** better highlighting ([c3bf420](https://github.com/liubang/nvimrc/commit/c3bf420d198b841cff47e062169fb62317e6840d))
