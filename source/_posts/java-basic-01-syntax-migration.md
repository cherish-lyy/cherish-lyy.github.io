---
title: Java 基础 01 · 语法迁移（C++ → Java）
date: 2026-12-16 15:30:00
tags: [Java, C++, 期末复习]
categories: [课程与考试, 期末复习]
---

这是 Java 基础语法与 C++ 的差异笔记：环境配置、Hello Java、输入输出、char、switch 等，只记两种语言不一样的地方。

<!-- more -->


> 前提：已有 C/C++ 基础语法。本文只记 **Java 与 C++ 不一样的地方**。
> 配套练习：`AplusB`（A+B）、`Iffor`（素数判断）、`Fib`（斐波那契）、`Calc`（四则运算）。

---

## 目录

- [1. 环境配置](#1-环境配置)
- [2. Hello, Java!](#2-hello-java)
- [3. 输入输出 A+B](#3-输入输出-ab)
- [4. char](#4-char)
- [5. switch](#5-switch)
- [6. 其他知识点](#6-其他知识点)

---

## 1. 环境配置

### 1.1 装 JDK 21（Java 的编译器和运行环境）

打开 PowerShell（Win 键 → 输入 `powershell` → 回车），执行：

```powershell
winget install --id EclipseAdoptium.Temurin.21.JDK -e --accept-package-agreements --accept-source-agreements
```

### 1.2 装 IDEA（写 Java 的 IDE）

```powershell
winget install --id JetBrains.IntelliJIDEA.Community -e --accept-package-agreements --accept-source-agreements
```

### 1.3 验证

关掉 PowerShell 重新打开（旧窗口读不到新装的环境变量），依次执行：

```powershell
java -version
javac -version
```

看到下面这种输出就成功：

```
openjdk version "21.0.x" ...
javac 21.0.x
```

### 1.4 第一个项目

1. 打开 IntelliJ IDEA，首次启动点 **Skip Import**
2. **New Project**，按下表填写：

| 项 | 填什么 |
|---|---|
| Name | `hello` |
| Location | 默认（`C:\Users\Alice\IdeaProjects\hello`） |
| Language | Java |
| Build system | IntelliJ |
| JDK | 自动显示 `21`（Eclipse Temurin 21）；没有就下拉选 21 |

3. 点 **Create**
4. 左侧展开 `hello` → 右键 `src` → **New → Java Class** → 输入类名 → 回车

> 新建类时 **类名 = 文件名**（`Main.java` 里的 `public class` 必须叫 `Main`）。
> IDEA 里输入 `psvm` 回车，可自动补全 `public static void main(String[] args)`。

---

## 2. Hello, Java!

```java
public class Main {                                // 一个类，文件名必须叫 Main.java
    public static void main(String[] args) {       // 程序入口 ≈ C++ 的 int main(int argc, char* argv[])
        System.out.println("Hello, Java!");        // 输出 ≈ cout << "Hello, Java!" << endl;
    }
}
```

入口行拆解：

| Java 写法 | 等价 C++ | 说明 |
|---|---|---|
| `public` | `public` | 公开，JVM 从外部调用入口需要它 |
| `static` | — | 属于类本身，不用 new 对象就能调用；入口必须这样写 |
| `void` | `void` | 没有返回值 |
| `main` | `main` | 入口名字固定，JVM 按这个名字找 |
| `String[] args` | `char* argv[]` | 命令行参数（字符串数组） |
| `System.out.println(...)` | `cout << ... << endl;` | `System` 内置类 → `out` 输出对象 → `println` 打印一行 |

三条规矩：

1. **所有代码必须写在类里面**，没有“游离的全局函数”（C++ 可以全局写 `int main(){}`，Java 不行）。
2. **入口签名固定**：`public static void main(String[] args)`，只有入口类需要写，别的类不用。
3. **类名 = 文件名**：`public class Main` 必须放在 `Main.java` 里。

---

## 3. 输入输出 A+B

```java
import java.util.Scanner;                           // ≈ #include，把 Scanner 引进来

public class AplusB {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);        // 造一个输入器 ≈ cin
        int a = sc.nextInt();                       // 读一个整数 ≈ cin >> a
        int b = sc.nextInt();                       // 读第二个 ≈ cin >> b
        System.out.println(a + b);                  // ≈ cout << a + b << endl;
    }
}
```

- `import ...;`：类似 `#include`，用到才写，结尾要有分号
- `new Scanner(System.in)`：与 C++ 的 `new` 类似创建对象，但**不用 delete**，垃圾回收（GC）自动处理
- `sc.nextInt()`：调用对象的方法用 `.`，不是 `->`

---

## 4. char

Java 的 8 种基本类型：`byte` `short` `int` `long` `float` `double` `char` `boolean`。
没有 `unsigned`（`char` 本身是 0~65535 的无符号），布尔叫 `boolean` 不是 `bool`。

**Java 的 `char` 是 16 位（UTF-16）**，C++ 的 `char` 是 8 位。

```java
char c = 'A';                       // 单引号
System.out.println(c);              // A
System.out.println((int) c);        // 65
System.out.println(c + 1);          // 66  ← 注意：char 参与运算会先变成 int
System.out.println((char) (c + 1)); // B

String s = "hello";
char d = s.charAt(1);               // 'e'  ← 字符串取字符用 charAt，不是 s[1]

// Scanner 没有 nextChar()：
char op = sc.next().charAt(0);      // 先读成字符串，再取第 0 个字符
```

- 比较：`char` 是基本类型，直接用 `==`（`if (op == '+')`）；`String` 必须用 `.equals()`
- 引号：`char` 用单引号 `'+'`，`String` 用双引号 `"+"`，不能混

---

## 5. switch

写法和 C 一样，但 Java 的 `switch` 支持 `char`、`String`、枚举：

```java
switch (op) {                       // op 是 char
    case '+':
        System.out.println(a + b);
        break;
    case '-':
        System.out.println(a - b);
        break;
    case '*':
        System.out.println(a * b);
        break;
    case '/':
        if (b == 0) System.out.println("Error");
        else System.out.println(a / b);
        break;
    default:
        System.out.println("Unknown operator");
}
```

- `case '+':` / `case "+":` 的引号要和变量类型匹配
- 不写 `break` 会“穿透”到下一个 case（和 C 一样）
- Java 14+ 可以写箭头形式，不用 `break`：

```java
switch (op) {
    case '+' -> System.out.println(a + b);
    case '-' -> System.out.println(a - b);
    default  -> System.out.println("Unknown operator");
}
```

### 完整示例：四则运算计算器（char 版）

```java
import java.util.Scanner;

public class Calc {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int a = sc.nextInt();
        char op = sc.next().charAt(0);   // 输入格式：7 * 3
        int b = sc.nextInt();

        switch (op) {
            case '+': System.out.println(a + b); break;
            case '-': System.out.println(a - b); break;
            case '*': System.out.println(a * b); break;
            case '/':
                if (b == 0) System.out.println("Error");
                else System.out.println(a / b);
                break;
            default: System.out.println("Unknown operator");
        }
    }
}
```

> 用 String 也一样：`String op = sc.next();` 然后 `if (op.equals("+"))`，或者 `switch (op) { case "+": ... }`。
> `7 / 2` 整数除法结果是 `3`；`b == 0` 时 `a / b` 会抛 `ArithmeticException`，要先判断。

---

## 6. 其他知识点

1. **数组**：`int[] a = new int[20];`，长度 `a.length`（不是 `sizeof`），元素默认初始化为 0；增强 for：`for (int x : a)`
2. **Scanner 常用**：`nextInt()` 读整数、`nextDouble()`、`next()` 读字符串（按空白分隔）、`sc.next().charAt(0)` 读字符
3. **字符串比较**：`op.equals("+")`，不能用 `==`（String 是对象，`==` 比的是引用）
4. **for / if / while / switch**：写法和 C++ 一样
5. **输出**：`System.out.print(...)` 不换行，`println(...)` 换行
6. **IDEA 提示**：红色 = 错误；黄色 = 警告/建议（不修也能跑）；绿色 ✓ = 拼写检查
