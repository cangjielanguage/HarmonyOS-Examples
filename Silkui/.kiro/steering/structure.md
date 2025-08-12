<!--
 * @Author: tb0912 tb0912@noreply.gitcode.com
 * @Date: 2025-07-18 13:41:46
 * @LastEditors: tb0912 tb0912@noreply.gitcode.com
 * @LastEditTime: 2025-07-18 13:43:00
 * @FilePath: /cangjieSilkui/.kiro/steering/structure.md
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
-->

# Project Structure

## Root Level

- `build-profile.json5`: Main build configuration defining modules and build modes
- `oh-package.json5`: Root package configuration with dev dependencies
- `hvigorfile.ts`: Hvigor build system configuration using Cangjie build support

## Core Modules

### `/entry` - Demo Application

- **Purpose**: Main application module showcasing SilkUI components
- **Type**: Entry module (generates installable HAP)
- **Key Files**:
    - `src/main/cangjie/`: Cangjie source code
    - `src/main/cangjie/cjpm.toml`: Cangjie package configuration
    - `src/main/module.json5`: HarmonyOS module manifest
    - `src/main/resources/`: Application resources (strings, images, etc.)

### `/libs/silkui` - UI Component Library

- **Purpose**: Reusable UI component library
- **Type**: HAR (HarmonyOS Archive) library
- **Key Files**:
    - `src/main/cangjie/`: Cangjie component implementations
    - `src/main/module.json5`: Library module manifest
    - `BuildProfile.ets`: Build configuration for the library

## Documentation

### `/docs/cangjie` - 仓颉语言开发文档

- **manual/**: 仓颉语言手册（中文版）
    - 基础数据类型、编程概念、类与接口
    - 函数、泛型、枚举与模式匹配
    - 并发编程、错误处理、反射与注解
    - 编译构建、包管理、FFI 等高级特性
- **libs/**: 标准库和扩展库 API 文档
    - std/: 标准库（集合、IO、数学、网络等）
    - encoding/: 编码库（JSON、Base64、URL 等）
    - crypto/: 加密库（摘要、密钥、证书等）
    - net/: 网络库（HTTP、TLS 等）
    - 其他专用库（压缩、日志、序列化等）
- **extra/**: 核心类型和功能扩展文档
    - 数组、字符串、哈希表等数据结构
    - 数字类型、元组、选项类型等

### `/docs-vue` - Component Documentation Website

- **Structure**:
    - `src/components/`: Vue components for documentation UI
    - `src/config/components/`: Component configuration files (JSON)
    - `src/views/`: Documentation pages and component demos
    - `public/images/demos/`: Demo images and assets
    - `scripts/copy-markdown.js`: Script to sync markdown content

## Configuration Files

- `.clang-format`, `.clang-tidy`, `.clangd`: C/C++ tooling configuration
- `code-linter.json5`: Code linting rules
- `local.properties`: Local development properties

## Build Artifacts

- `.hvigor/`: Hvigor build cache and reports
- `oh_modules/`: HarmonyOS package dependencies
- `build/`: Compiled output (generated)

## Naming Conventions

- **Modules**: Use kebab-case for directory names (`silkui`, `entry`)
- **Cangjie Files**: Follow Cangjie naming conventions
- **Resources**: Use snake_case for resource files
- **Configuration**: Use `.json5` extension for configuration files