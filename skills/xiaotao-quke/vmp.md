# vmp.md — VMProtect 专项(L2 脱壳 + L3 去虚化 + VMP 反调试 + 样本)

> 从 vmp-re 技能并入本技能。语言中文。合法范围: 自有程序/授权样本/CTF。
> 总纲(GSOP/置信度/OEP三板斧/成功标准/provenance)在本技能 `SKILL.md`; 反调试通用打法在 `anti-debug.md` -- 本文件只放 VMP 特有内容。

## 何时读本文件

- `scan.ps1`/DIE/Exeinfo 报告 VMProtect (`.vmp0/.vmp1/.vmp2` section, 高熵 packed, `vmp/VMProtect` 字符串)
- 需要还原 VM 虚拟化代码 / 脱非虚拟化壳区段 / 绕 VMP 反调试 / 找练习样本

## 识别信号(确认是 VMP 而非别的, 详表见 `xiaotao-win-flow/references/tool-registry.md Sec.1.5`)

- PE section `.vmp0/.vmp1/.vmp2`; `strings|grep -i vmp`
- VM 入口 = push/pop 重型序言(保存全部寄存器); handler 表 = 大间接跳转 `jmp [reg+imm]`
- **同 opcode 每 build 不同 handler (Mutation 引擎)** — 确认 "mutated" 而非仅 packed
- 熵 > ~7.5 (packed)

## ⚡ 决策树 (30秒内路由)

```
VMProtect 栈 = 壳区段(解包) + 原生Mutation混淆 + 虚拟化(L3) + 反调试
                │
                ├─ 目标逻辑被虚拟化 (VMENTER 存在)?
                │     ├─ YES 纯函数(1基本块/无副作用)  → 去虚化: Triton-VMP / MogVMP (静态CFG)
                │     ├─ YES 非纯函数(CFG/外部调用/net) → mogvmp --continue / handler手动 / black-box边界hook
                │     └─ NO 只是 packed/轻Mutation      → L2脱壳: OEP→dump→Scylla IAT(下文)
                │
                ├─ 反调试触发?  → 下文「VMP 反调试」+ anti-debug.md 梯子(ScyllaHide→VMPHide(内核)→VT)
                │
                └─ 分不清是什么壳 → SKILL.md 快速识别表; 不确定 → 对照 sprotect.md 的 SE-vs-VMP 表
```

## L2 脱壳 (未虚拟化 / 仅 packed / 轻 Mutation)

四步: 查壳确认 → 定位 OEP → dump → 修复 IAT。反调试先行(下文 + anti-debug.md)。

### 1. 查壳/确认
- DIE / Exeinfo PE / `scan.ps1` 确认 VMP 版本与打包选项。
- 看 section: `.vmp0/.vmp1/.vmp2`; 熵>7.5 通常 packed。

### 2. 定位 OEP (三板斧, 按优先级)
| 方法 | 原理 | 注意 |
|---|---|---|
| **ESP 定律** | 壳入口第一条 push 后, 对 ESP 下硬件访问断点, 第一次断下近 OEP | VMP 3 常不标准, 备选 |
| **VirtualAlloc 硬件写断点** | 壳解压必然分配内存 → 断下后回退 .text | 3.x 常用 |
| **.text 内存执行断点** | 壳跳回原代码区执行时命中 | 需先定位原代码段 |

OEP 判断: 附近应有 `push ebp; mov ebp,esp` 或 CRT 初始化(IDA 自动分析确认非壳 stub)。

### 3. Dump
- **Scylla** (首选) / LordPE / pe-sieve 抓内存映像。
- VMP 3.x: `VMPDump` (动态 dump + IAT 修复, 0xnobody/vmpdump)。

### 4. 修复 IAT
- Scylla: `IAT Autosearch → Get Imports → Fix Dump`。
- VMP 3.x IAT 加密严重 → `VMPStatic`(Go, 1.x-3.x 重建 PE) / `VMP.NET-Kill`(.NET)。
- IAT 修完跑不起来 → 查重定位表 + 区段权限(RWX)。

> 关键认知: **IAT 修复不难, VM 代码还原才难**。脱壳后仍遇虚拟化函数 → 转下文「L3 去虚化」。

### VMP 脱壳工具清单
| 工具 | 适用 | 状态 |
|---|---|---|
| Scylla / ImportREC | 通用 IAT | 必装 |
| VMPDump (0xnobody/vmpdump) | VMP 3.x x64 dump+IAT | 2020 老但成熟 |
| VMPStatic (notsnakesilent) | VMP 1.x-3.x 静态重建 PE | 2026 活跃 |
| YuroGod/VMPStaticUnpacker | VMP 3.9.5 静态(无 IAT 修) | 2026 |
| keowu/birosca | VMP 1.x-1.9x 动态(找 vmexit 上下文切换) | 老但特定版本唯一 |

### 驱动 (.sys) 注意
- VMP 壳内核驱动(EasyAntiCheat.sys 等) → 只进隔离 VM; 内核脱壳看 `xiaotao-win-flow/references/ida-re` 驱动流程。

## L3 去虚化 (核心)

> **目标**: 把 VM 字节码还原回可读的原始语义。手段: 符号执行(Triton) / 静态提升(MogVMP, Remill+LLVM)。
> **原则**: 只还原你需要的路径, 不要试图全程序去虚拟化(CTF/目标通常 trace 单个操作即可)。

### 工具矩阵 (2026-09 核实的活跃度/适用性)

| 工具 | 技术路线 | 适用 | 状态/限制 |
|---|---|---|---|
| **MogVMP** (eversinc33/MogVMP, 2026-05, C++) | Remill 提升 VM handler 到 LLVM IR → LLVM passes 去虚层 | **VMP 3.0-3.5 x86** 静态, 无需 trace; 支持 CFG 分叉恢复 | PoC 质量, 多 VM 用 `--continue`; 目标是**可读 IR** 而非重编译 |
| **NoVmp** (can1357/NoVmp) | 静态解析 VM 字节码 → VTIL | VMP 3.0-3.5 x64 | 成熟, 输出 VTIL / x64 |
| **Triton-VMP** (JonathanSalwan/VMProtect-devirtualization) | Pin trace + Triton 符号执行 | 纯函数单基本块 100%, 2块实验性 | 需 trace; 输出 LLVM IR → 可重编译 |
| **VMPDump** (0xnobody/vmpdump) | 动态 dump + IAT 修复 | VMP 3.x x64 非虚/轻虚 | 2020 老但成熟 |
| **Titan** (archercreat/titan) | Triton 符号执行去虚 | VMP x64 | 2026-09 仍活跃 |
| VMPStatic (notsnakesilent) | Go 静态 unpack 1.x-3.x | unpack 用 | 2026 活跃 |
| de4vmp / VMP-Devirtualizer.NET | .NET 版 VMP | .NET 目标 | 2026 活跃 |

### 首选流程: MogVMP (静态, 免 trace)

```sh
# 1. clone (含子模块 remill)
git clone --recurse-submodules https://github.com/eversinc33/MogVMP
cmake --preset default && cmake --build build

# 2. 找 VMENTER 地址 (用附带的 PIN 工具跑 trace 抓入口)
#    或静态: 搜 VM 分发循环特征 pushad/大间接跳转 jmp [reg+imm]

# 3. 还原一个 VM 入口
lifter --vmenter 0x004040ED ./target.vmp.exe out.ll
#    多 VM / 外部调用
lifter --vmenter 0x0040C890 --continue 0x4312d7,0x41F618 ./devirtualize-me.exe devirt.ll

# 4. 验证: opt -O3 后对照原始逻辑 / 运行等价性
```

### 备选: Triton-VMP 七步 (field-verified, 需 trace, 纯函数)

1. 确认纯函数(单/双基本块, 无 I/O 副作用, 输入→单输出)
2. `git clone https://github.com/JonathanSalwan/VMProtect-devirtualization`
3. 给样本加壳(VMProtectSDK 或正版, 选 Virtualization)
4. Pin 采集 trace: `pin.exe -t MyPinTool.dll -o trace.json -- target.vmp.exe args`
5. `attack_vmp.py` 逐条喂 trace, Triton 将 VM 状态替换为符号表达式
6. 符号化简吞掉 VM 分发/解密循环 → 得到原始轨迹语义
7. LLVM IR → `opt -O3` 重编译 → 对照原版输出验证

**实证**: sample1 `int x+y`(15KB→3MB 膨胀) → 还原 `add i32 %SymVar_0, %SymVar_1`; sample4 双块还原完整 MBA 链。

### CTF 侧重
> 往往 trace 单个 crypto/比较操作 比全程序去虚便宜: Frida/Stalker 挂钩 VM dispatch jump, 记 handler 索引+操作数。

## VMP 反调试 (VMP 特有; 通用 13 类检测→绕过表见 anti-debug.md)

> VMP 反调试贯穿始终: 入口序言 + VM handler 内部都有检测。绕过按层: usermode(ScyllaHide) / 内核(VMPHide 驱动)。

**VMP 3.x 实测检测点**(通用表已覆盖 PEB/NtQuery/ThreadHide/断点扫描/时间差/反硬件断点/CRC 完整性, 此处只列 VMP 特有):
| 检测 | 绕过 |
|---|---|
| **API 调用断点检测**(`VirtualAlloc`/`GetVersion`/`NtQuerySystemInformation` 被断点) | 硬件断点精准定位, 别泛滥下断 |
| VM handler 内嵌 debugger/VM 检测(不只是入口) | 见 anti-debug.md「反VM」行 + VMPHide 的 anti-VM 项 |

**动手顺序 (x64dbg + ScyllaHide)**:
1. x64dbg 插件目录放 ScyllaHide, 勾选全部 NtQuery/NtSet/PEB 隐藏项(高隐蔽模式)。
2. **用硬件断点或内存断点**定位(软断点会被 0xCC 扫描抓)。
3. VMP 3.9+ 若 Handler 内部自检 CRC → 打开 VMPHide 驱动版 / 或直接 dump 后静态分析(不碰反调试)。
4. anti-VM (cpuid) → VMPHide 的 .vmx `hypervisor.cpuid.v0="FALSE"` 或 qemu-anti-detection 补丁。

升级梯(ScyllaHide→TitanHide/VMPHide→HyperHide/VT)与 stop-loss 见 `anti-debug.md`。

## 练习样本/版本对照

> 本地已有大量真实样本, clone 在 `c:\6月\学习案例\VMP案例\`。

### 版本矩阵 (usernombre/VMProtect-Demo-Samples)
`VMP案例/VMProtect-Demo-Samples/samples/`
- `original/`: conditional/math/printf 未加壳原版(先逆这些)
- `3.0.0 / 3.2.0 / 3.4.0 / 3.10.0/`: 每版 pack/virt/antidbg 三件套
- 练法: 原版逆逻辑 → 虚拟化版找同一函数 → 跨版本对比 VM 结构

### Triton 六样本 (JonathanSalwan/VMProtect-devirtualization)
`VMP案例/VMProtect-devirtualization/vmp_binaries/`
- 每样本四件套: 源码 .c / 未加壳 .bin / 加壳 .vmp.bin / trace + devirt/*.ll
- sample1: `x+y`(add), sample2: 位操作, sample4: 双基本块 MBA, sample5/6: 分支
- 最完整对照: 还原结果 `.ll` 直接看

### 带 trace 的实战 (vmp-samples/test1)
`VMP案例/vmp-samples/test1/`
- test.vmp.cpp 一句 `IsDebuggerPresent()` 被虚拟化
- x64dbg_trace.log: VIP→opcode→handler 逐条, 理解 VMP 三要素
- JMP算法跟踪.log: 分发伪码; test.vmp.exe.i64: 现成 IDA 数据库

### 真实 CTF 赛题
- `VMP案例/adworld.xctf-REVERSE/052-mfc逆向-200/`: VMP 1.6-2.05 壳 MFC, 自带解题步骤+答案 code.cpp+截图 (案例: 环境接口优先, 用 SendMessage(0x464) 触发程序自解密, 不硬脱)

### 内核驱动样本 (⚠️ 只进 VM)
- `VMP案例/vmp-samples/EasyAntiCheat.sys` / `wxcliker64.sys` — VMP 壳内核驱动

### 社区/在线
- [DevirtualizeMe - VMProtect 3.0.9](https://forum.tuts4you.com/topic/39481-devirtualizeme-vmprotect-309/): MogVMP 官方测试样本
- 吾爱/看雪 CrackMe 板块: 搜 `vmprotect` 关键词

## 铁律 (继承 xiaotao-win-flow)
- **未脱壳 = 禁用 IDA**(packed bytes 是 stub/0/VM, 死路)。先 dump 明文再 IDA。
- 不 fake 结果、不 fake-server 替代攻击真壳、不 patch 无授权。
- 工具缺失 ≠ 装, 给出工具+来源+等用户(bochs/hyperhide/whatever)。
- 每次动作记录 attempts.md (shell名/版本/层/结果)。
- 硬件断点被检测(崩溃/自毁) → 立即降级为内存访问断点或改用 dump 后静态分析。
- 一切 .sys 驱动样本只在隔离 VM 里做。
