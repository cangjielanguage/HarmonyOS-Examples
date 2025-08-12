<!--
 * @Author: tb0912 tb0912@noreply.gitcode.com
 * @Date: 2025-07-18 13:41:25
 * @LastEditors: tb0912 tb0912@noreply.gitcode.com
 * @LastEditTime: 2025-07-18 13:45:48
 * @FilePath: /cangjieSilkui/.kiro/steering/tech.md
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
-->

# Technology Stack

## Build System

- **Hvigor**: Primary build system for HarmonyOS projects
- **CJPM**: Cangjie Package Manager for dependency management
- **DevEco Studio**: Recommended IDE for HarmonyOS development

## Core Technologies

- **Cangjie**: Primary programming language (version 0.53.19+)
- **HarmonyOS SDK**: Version 5.0.3(15) minimum compatibility
- **HAR Packaging**: HarmonyOS Archive format for library distribution

## Documentation Stack

- **Vue.js 3**: Frontend framework for documentation site
- **Vite**: Build tool and dev server
- **Markdown-it**: Markdown processing
- **Highlight.js/Prism.js**: Code syntax highlighting
- **Sass**: CSS preprocessing

## Common Commands

### Building the Project

```bash
# Build entire project
hvigor assembleHap

# Build in debug mode
hvigor assembleHap --mode debug

# Build in release mode
hvigor assembleHap --mode release

# Clean build
hvigor clean
```

### Documentation

```bash
# Start documentation dev server
cd docs-vue
npm run dev

# Build documentation
npm run build

# Copy markdown files
npm run copy-markdown
```

### Testing

- Uses `@ohos/hypium` for unit testing
- Uses `@ohos/hamock` for mocking in tests

## Environment Variables

- `DEVECO_CANGJIE_HOME`: Cangjie compiler and toolchain path
- `AARCH64_LIBS`, `X86_64_OHOS_LIBS`: Architecture-specific library paths