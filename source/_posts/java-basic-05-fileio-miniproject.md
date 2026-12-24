---
title: Java 基础 05 · 文件 IO + 小项目（命令行记账本）
date: 2026-12-25 02:18:00
tags: [Java, 期末复习]
categories: [课程与考试, 期末复习]
---

这是 Java 基础第五讲笔记：文件读写（File / BufferedReader / Writer）、异常处理，以及用它们做的一个命令行记账本小项目。

<!-- more -->


> Day 5 笔记。配套代码：`Record.java`、`Main.java`（命令行记账本）。
> 目标：程序关掉再打开，数据还在。

## 目录

- [1. File 类](#1-file-类)
- [2. 写文件 PrintWriter](#2-写文件-printwriter)
- [3. 读文件](#3-读文件)
- [4. try-with-resources 与三条规则](#4-try-with-resources-与三条规则)
- [5. 小项目：命令行记账本](#5-小项目命令行记账本)
- [6. 易错点](#6-易错点)

---

## 1. File 类

```java
import java.io.File;

File f = new File("C:/Users/Alice/test.txt");   // 给一个路径

System.out.println(f.exists());          // 文件在不在？true/false
System.out.println(f.getName());         // test.txt
System.out.println(f.getAbsolutePath()); // 完整路径
System.out.println(f.length());          // 字节数
```

- `File` 只是“**路径对象**”，不负责读写内容；读写要用后面的 `PrintWriter`、`BufferedReader`
- **路径注意**：如果写相对路径 `new File("data.txt")`，在 IDEA 里它的基准目录是**项目根目录**（`C:\Users\Alice\IdeaProjects\hello`），**不是 `src`**，很容易找不到文件。练习时建议直接写绝对路径，例如 `C:/Users/Alice/test.txt`（斜杠用 `/` 或 `\\` 都可以）

## 2. 写文件 PrintWriter

```java
import java.io.PrintWriter;
import java.io.IOException;

try (PrintWriter pw = new PrintWriter("C:/Users/Alice/out.txt")) {
    pw.println("hello");
    pw.println(123);
} catch (IOException e) {
    System.out.println("写文件失败: " + e.getMessage());
}
```

- `try (在这里创建资源)` 叫 **try-with-resources**：离开大括号时**自动 `close()`**，不用自己记得关闭
- `PrintWriter` 写文件失败会抛 `IOException`，这是个 **checked 异常**，必须 catch 或 throws —— 否则编译不过

## 3. 读文件

**方式 A：`Scanner`**（和读键盘一样写法）

```java
try (Scanner fs = new Scanner(new File("C:/Users/Alice/in.txt"))) {
    while (fs.hasNextInt()) {        // 还有没有整数
        System.out.println(fs.nextInt());
    }
}
```

**方式 B：`BufferedReader`** 一行一行读（最常用）

```java
import java.io.BufferedReader;
import java.io.FileReader;

try (BufferedReader br = new BufferedReader(new FileReader("C:/Users/Alice/in.txt"))) {
    String line;
    while ((line = br.readLine()) != null) {   // 读到末尾 readLine() 返回 null
        System.out.println(line);
    }
} catch (IOException e) {
    System.out.println("读文件失败: " + e.getMessage());
}
```

`while ((line = br.readLine()) != null)` 和 C 的 `while ((c = getchar()) != EOF)` 是同一种写法。

## 4. try-with-resources 与三条规则

1. **读/写文件都要 `try-catch IOException`**（checked 异常，编译器强制）
2. 用 **try-with-resources** 自动关闭文件
3. 练习用**绝对路径**，避免“文件找不到”

## 5. 小项目：命令行记账本

### 功能

- 菜单：1 添加 / 2 查看全部 / 3 统计总额 / 4 删除一条 / 0 退出并保存
- **启动时自动读档**（上次记的账还在）

### 文件结构

| 文件 | 职责 |
|---|---|
| `Record.java` | 一条账目：`name`、`amount`、getter、`toString` |
| `Main.java` | 菜单循环 + `ArrayList<Record>` + 增/查/删 + 读档/存盘 |

### Record.java

```java
public class Record {
    private String name;
    private double amount;

    public Record(String name, double amount) {
        this.name = name;
        this.amount = amount;
    }

    public String getName() {
        return this.name;
    }

    public double getAmount() {
        return this.amount;
    }

    @Override
    public String toString() {
        return name + " " + amount;
    }
}
```

### Main.java

```java
import java.io.BufferedReader;
import java.io.File;
import java.io.FileReader;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.ArrayList;
import java.util.Scanner;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        ArrayList<Record> list = new ArrayList<>();

        // 启动：读档（文件存在才读）
        File f = new File("C:/Users/Alice/records.txt");
        if (f.exists()) {
            try (BufferedReader br = new BufferedReader(new FileReader(f))) {
                String line;
                while ((line = br.readLine()) != null) {
                    String[] parts = line.split(",");
                    list.add(new Record(parts[0], Double.parseDouble(parts[1])));
                }
            } catch (IOException e) {
                System.out.println("读档失败：" + e.getMessage());
            }
        }

        while (true) {
            System.out.println("==== 记账本 ====");
            System.out.println("1. 添加账目");
            System.out.println("2. 查看全部");
            System.out.println("3. 统计总额");
            System.out.println("4. 删除一条");
            System.out.println("0. 退出");
            System.out.print("请选择: ");

            int op = sc.nextInt();
            switch (op) {
                case 1:
                    System.out.print("备注: ");
                    String a = sc.next();
                    System.out.print("金额: ");
                    double b = sc.nextDouble();
                    list.add(new Record(a, b));
                    System.out.println("已添加！");
                    break;
                case 2:
                    if (list.isEmpty()) System.out.println("还没有账目");
                    for (int i = 0; i < list.size(); ++i) {
                        System.out.println(i + ". " + list.get(i));
                    }
                    break;
                case 3:
                    double sum = 0.0;
                    for (Record c : list) {
                        sum += c.getAmount();
                    }
                    System.out.println("共 " + list.size() + " 条，总额 " + sum);
                    break;
                case 4:
                    System.out.print("要删除的序号：");
                    int idx = sc.nextInt();
                    if (idx >= 0 && idx < list.size()) {
                        list.remove(idx);
                        System.out.println("已删除");
                    } else {
                        System.out.println("序号不存在");
                    }
                    break;
                case 0:
                    // 退出时存盘
                    try (PrintWriter pw = new PrintWriter("C:/Users/Alice/records.txt")) {
                        for (Record r : list) {
                            pw.println(r.getName() + "," + r.getAmount());
                        }
                    } catch (IOException e) {
                        System.out.println("存盘失败：" + e.getMessage());
                    }
                    System.out.println("已保存，再见");
                    return;
                default:
                    System.out.println("没有这个选项");
            }
        }
    }
}
```

### 小项目要点

- **读档放在 `while (true)` 之前**：只读一次；**存盘放在 case 0、`return` 之前**
- 文件格式：每行 `备注,金额`；读的时候用 `line.split(",")` 拆成 `String[]`，金额用 `Double.parseDouble` 转回 double
- **删除按序号**：`case 2` 显示 `序号. 账目`，`case 4` 读序号 `list.remove(idx)`，并先判断下标是否越界
- 存盘路径和读档路径**必须一模一样**（`C:/Users/Alice/records.txt`）

## 6. 易错点（练习里踩过的）

| 错误 | 正确做法 |
|---|---|
| `new file(...)`、没 import `File` | `new File(...)` + `import java.io.File;` |
| 读档路径 `C:/User/Alice/...` 和存盘路径 `C:/Users/Alice/...` 不一致 | 两处统一成 `C:/Users/Alice/records.txt` |
| `liat.add(...)` | `list.add(...)` |
| `for (Record c : list) { list.remove(c); }` | 抛 `ConcurrentModificationException` → 用下标循环 `list.remove(i); break;`，或按序号 `list.remove(idx)` |
| 读档代码写在 `while (true)` 里面 | 读档放循环之前，只读一次 |
| `list.get(i).name` 直接访问私有字段 | 用 `getName()` / `getAmount()`，或直接 `println(list.get(i))` 走 `toString()` |
