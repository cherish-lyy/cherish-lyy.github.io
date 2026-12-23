---
title: Java 基础 02 · 类与对象 + String + StringBuilder
date: 2026-12-21 17:38:00
tags: [Java, 期末复习]
categories: [课程与考试, 期末复习]
---

这是 Java 基础第二讲笔记：类与对象的基本写法、String 的不可变性、StringBuilder 的使用场景。

<!-- more -->


> Day 2 笔记。配套练习：`Book`、`Main`、`title`（字符统计 / 回文）、`StringBuilder` 三题。

## 目录

- [1. 定义一个类](#1-定义一个类)
- [2. 创建对象](#2-创建对象)
- [3. 构造器](#3-构造器)
- [4. toString 打印对象时自动调用](#4-tostring-打印对象时自动调用)
- [5. 封装与访问修饰符](#5-封装与访问修饰符)
- [6. String 不可变](#6-string-不可变)
- [7. String 常用方法](#7-string-常用方法)
- [8. String 怎么比较](#8-string-怎么比较)
- [9. static](#9-static)
- [10. package](#10-package)
- [11. StringBuilder](#11-stringbuilder)

---

## 1. 定义一个类

C++ 写法：

```cpp
struct Book {
    string title;
    double price;
};
```

Java：

```java
public class Book {
    String title;
    double price;

    void show() {
        System.out.println(title + " " + price);
    }
}                // ← 这里不要写分号（C++ 的 struct/class 结尾要写 ;）
```

- 字段有默认值：`int` 0、`double` 0.0、`boolean` false、对象 null（C++ 里是垃圾值）

## 2. 创建对象

```java
Book b = new Book();   // 跟 C++ 一样用 new，但不用 delete（GC 自动回收）
b.title = "Java 入门";
b.price = 59.9;
b.show();
```

关键：**Java 没有“栈上的对象”，所有对象都在堆上**，`b` 里存的是地址（引用），相当于 C++ 的指针。所以：

```java
Book c = b;            // c 和 b 指向同一个对象
c.price = 99.9;        // b.price 也变成 99.9
```

没有赋值的引用是 `null`，直接访问会抛 `NullPointerException`。

## 3. 构造器

跟 C++ 的构造函数一模一样，**名字 = 类名，没有返回值类型**：

```java
public class Book {
    String title;
    double price;

    public Book(String title, double price) {   // 构造器
        this.title = title;                     // this 区分字段和参数，和 C++ 一样
        this.price = price;
    }
}

Book b = new Book("Java 入门", 59.9);
```

- 一个构造器都不写 → 编译器送一个无参构造器 `public Book() {}`
- 一旦写了带参数的，送的那个就没了（要无参得自己补写一行 `public Book() {}`）
- 构造器可以重载

## 4. toString 打印对象时自动调用

Java 特有：`System.out.println(b)` 会自动变成 `System.out.println(b.toString())`。

```java
@Override
public String toString() {
    return "Book{title='" + title + "', price=" + price + "}";
}
```

`@Override` 是注解，表示“我在重写父类方法”；不写也能运行，但建议写，名字写错能提前报错。

## 5. 封装与访问修饰符

```java
public class Book {
    private String title;

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }
}
```

| 修饰符 | 谁能访问 |
|---|---|
| `public` | 所有人 |
| `private` | 只有本类 |
| `protected` | 本包 + 子类 |
| 不写（默认） | 同一个包内 |

## 6. String 不可变

```java
String s = "hello";
s = s + " world";          // 原来的 "hello" 没变，s 指向了一个新字符串
```

每次修改都会生成新对象，所以循环里用 `+` 拼接会变慢（下一课 `StringBuilder` 会解决这个问题）。

## 7. String 常用方法

| 方法 | 作用 | 例子 |
|---|---|---|
| `length()` | 长度 | `"hello".length()` → 5 |
| `charAt(i)` | 第 i 个字符 | `"hello".charAt(1)` → `'e'` |
| `substring(a, b)` | 截 `[a, b)`，含头不含尾 | `"hello".substring(1, 3)` → `"el"` |
| `substring(a)` | 从 a 到末尾 | `"hello".substring(2)` → `"llo"` |
| `indexOf("l")` | 第一次出现位置，没有返回 -1 | `"hello".indexOf("l")` → 2 |
| `contains("ll")` | 是否包含 | `true` |
| `equals(s)` | 内容相等 | 见下面一节 |
| `equalsIgnoreCase` | 忽略大小写比较 | |
| `startsWith / endsWith` | 前缀、后缀 | |
| `toUpperCase / toLowerCase` | 大小写转换 | |
| `trim()` | 去首尾空白 | |
| `split(",")` | 按分隔符切成数组 | `"a,b,c".split(",")` |
| `replace("a", "b")` | 替换 | |
| `isEmpty()` | 是否空串 | |
| `toCharArray()` | 转字符数组 | |

## 8. String 怎么比较

- `==` 比较**地址**（是不是同一个对象）
- `equals` 比较**内容**

```java
String a = "hello";
String b = "hello";
String c = new String("hello");

System.out.println(a == b);                // true  ← 字面量在常量池里是同一个对象（碰巧）
System.out.println(a == c);                // false ← c 是新造的
System.out.println(a.equals(c));           // true  ✅ 永远用 equals
```

结论：**基本类型（int、char…）用 `==`，对象（String…）用 `equals`。**

## 9. static

### 9.1 不加 static：字段属于每个对象

```java
public class Student {
    String name;      // 每个学生各有各的 name
}
```

```java
Student s1 = new Student();
s1.name = "小明";
Student s2 = new Student();
s2.name = "小红";

System.out.println(s1.name);   // 小明
System.out.println(s2.name);   // 小红
```

`name` 各记各的，改 `s1` 不影响 `s2`。

### 9.2 加 static：字段属于类，所有人共用一份

```java
public class Student {
    String name;              // 每人一份
    static int count = 0;     // 全班共用这一份
}
```

```java
Student s1 = new Student();
s1.count++;                   // 1
Student s2 = new Student();
s2.count++;                   // 2

System.out.println(Student.count);  // 2
System.out.println(s1.count);       // 2
System.out.println(s2.count);       // 2
```

**加了 static = 属于类，不加 static = 属于对象。** 三个写法访问的都是同一份数据，用 `类名.count` 最清楚。

### 9.3 写在字段上：类变量

```java
public class Counter {
    static int count = 0;      // 所有对象共用这一份

    Counter() { count++; }     // 每 new 一个对象就 +1
}
```

```java
Counter c1 = new Counter();
Counter c2 = new Counter();
System.out.println(Counter.count);   // 2 ← 用 类名.字段 访问，不用 new
```

### 9.4 写在方法上：类方法

```java
public class Util {
    static int add(int a, int b) {
        return a + b;
    }
}
// 用法：Util.add(3, 5)
```

### 9.5 为什么 static 方法里不能直接用实例字段

```java
public class Student {
    String name;

    static void hello() {
        System.out.println(name);   // ❌ 编译报错
    }
}
```

想一下：`hello()` 是 static 的，用 `Student.hello()` 调用时**没有 s1、也没有 s2**，那 `name` 是谁的？没人知道 → Java 直接禁止。

```java
public class Student {
    String name;

    void hello() {                  // 不加 static
        System.out.println(name);   // ✅ 可以
    }
}
```

因为不加 static 时，必须写 `s1.hello()` 来调用，那时已经知道是 `s1` 这个对象。

### 9.6 回到 main

```java
public class Main {
    public static void main(String[] args) {
        Book b = new Book("Java 入门", 59.9);   // 必须先 new 出对象
        System.out.println(b.getTitle());       // 通过对象 b 访问
    }
}
```

`main` 也是 static 的 → `main` 里**没有“当前对象”**，所以不能直接写 `title`，必须先 `new` 一个对象。

### 9.7 Math.max 的例子

```java
int m = Math.max(3, 5);     // 直接用 类名.方法，不用 new Math()
```

`Math` 里的方法全是 static 的——它是一堆工具（求最大值、求平方根……），不针对某个具体对象，像“一个计算器”。

### 9.8 总结

| 类型 | 什么时候用 | 例子 |
|---|---|---|
| 加 `static` | 属于整个类、大家共用 | `Student.count`、`Counter.count` |
| 加 `static` | 纯工具方法 | `Math.max()`、`Util.add()` |
| 加 `static` | 程序入口 | `main` |
| 不加 `static` | 属于某个具体对象的数据/行为 | `Student.name`、`book.getTitle()` |

## 10. package

**package 就是“给类分文件夹”。** 你写过的这行里就有：

```java
import java.util.Scanner;
//      └─包名─┘ └类名┘
```

`java.util` 是**包名**（文件夹），`Scanner` 是里面的**类**；这行意思是“把 `java.util` 这个文件夹里的 `Scanner` 拿过来用”。

- 在文件第一行写 `package com.example;` → 这个类住在 `com.example` 里，全名变成 `com.example.Book`
- 别人要用它：`import com.example.Book;`
- 不写 → 住在“默认包”（没有文件夹）；练习阶段先不写
- 作用：**防止重名**（两个人各写一个 `Book`，放不同包里就不打架）

## 11. StringBuilder

**为什么要它**：`String` 不可变，循环里用 `+` 拼接时每次都会生成一个新对象，太慢。`StringBuilder` 是“可变的字符串”，拼接修改都在同一个对象上完成。

```java
StringBuilder ss = new StringBuilder();
ss.append("hello");          // 追加字符串
ss.append(' ');              // 追加字符
ss.append(123);              // 追加任意类型
System.out.println(ss.toString());    // hello 123

StringBuilder r = new StringBuilder("hello").reverse();        // 反转
System.out.println(r.toString());    // olleh
```

| 方法 | 作用 |
|---|---|
| `append(x)` | 追加，x 可以是任意类型 |
| `reverse()` | 反转 |
| `toString()` | 转成 String |
| `length()` / `charAt(i)` | 同 String |
| `deleteCharAt(i)` / `insert(i, s)` | 删 / 插 |

还可以链式调用：`sb.append(1).append(2).append(3);`
