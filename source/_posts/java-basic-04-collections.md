---
title: Java 基础 04 · 集合框架 + 排序 + 异常
date: 2026-12-23 22:50:00
tags: [Java, 期末复习]
categories: [课程与考试, 期末复习]
---

这是 Java 基础第四讲笔记：集合框架（List / Set / Map）、排序（Comparable / Comparator）、异常处理。

<!-- more -->


> Day 4 笔记。配套练习：ArrayList 求和/最大/倒序、HashSet 去重、HashMap 词频统计、Student 排序、try-catch 与自定义异常。

## 目录

- [1. 为什么需要 ArrayList](#1-为什么需要-arraylist)
- [2. ArrayList 常用方法](#2-arraylist-常用方法)
- [3. 遍历](#3-遍历)
- [4. 泛型与包装类](#4-泛型与包装类)
- [5. HashSet 自动去重](#5-hashset-自动去重)
- [6. HashMap 键值对](#6-hashmap-键值对)
- [7. 三个容器对比](#7-三个容器对比)
- [8. 给数字字符串排序](#8-给数字字符串排序)
- [9. 给对象排序](#9-给对象排序)
- [10. 异常 try-catch](#10-异常-try-catch)
- [11. 多个 catch 与 throw 和 throws](#11-多个-catch-与-throw-和-throws)
- [12. 自定义异常](#12-自定义异常)
- [13. 易错点](#13-易错点)

---

## 1. 为什么需要 ArrayList

数组长度固定，`new int[5]` 永远是 5 个；**ArrayList 是可变的**——想加就加，长度会自动增加。

```java
import java.util.ArrayList;      // 要用 import，跟 Scanner 一样

ArrayList<String> list = new ArrayList<>();   // <String> 表示“这个列表只能放 String”
```

`<String>` 就是**泛型**：限制容器里放的类型。不写也能编译（会有警告），要养成写的习惯。

## 2. ArrayList 常用方法

| 方法 | 作用 | 例子 |
|---|---|---|
| `add(x)` | 末尾添加 | `list.add("a");` |
| `add(i, x)` | 在第 i 位插入 | `list.add(0, "z");` |
| `get(i)` | 取第 i 个 | `list.get(0)` → `"a"` |
| `set(i, x)` | 修改第 i 个 | `list.set(0, "b");` |
| `remove(i)` | 删第 i 个 | `list.remove(0);` |
| `remove("a")` | 删掉等于 "a" 的元素（按值） | `list.remove("a");` |
| `size()` | 元素个数 | `list.size()` |
| `contains(x)` | 是否包含 | `list.contains("a")` |
| `isEmpty()` | 是否为空 | `list.isEmpty()` |
| `clear()` | 清空 | `list.clear();` |

和数组对比，有三点区别：

- 数组用 `a.length` 取长度，ArrayList 用 `list.size()`（**注意带括号**）
- 数组用 `a[i]` 访问，ArrayList 用 `list.get(i)`（不能用 `[]`）
- 数组长度固定，ArrayList 可以动态增加和删除

## 3. 遍历

```java
for (String s : list) {                  // 增强 for，和数组一样
    System.out.println(s);
}

for (int i = 0; i < list.size(); ++i) {  // 下标循环
    System.out.println(list.get(i));
}
```

## 4. 泛型与包装类

泛型**只能放“对象”，不能放基本类型**：

```java
ArrayList<int> a = new ArrayList<int>();      // ❌ 编译错误
ArrayList<Integer> a = new ArrayList<>();     // ✅ 用包装类 Integer
```

| 基本类型 | 包装类 |
|---|---|
| `int` | `Integer` |
| `double` | `Double` |
| `char` | `Character` |
| `boolean` | `Boolean` |

Java 会自动在基本类型和包装类之间转换，称为**自动装箱 / 拆箱**：

```java
ArrayList<Integer> a = new ArrayList<>();
a.add(5);              // 自动装箱：5 → Integer(5)
int x = a.get(0);      // 自动拆箱：Integer → int
```

所以 `ArrayList<Integer>` 当成 `int` 数组用就行。注意：`Integer` 是对象，比较用 `.equals()`，别用 `==`（超出 -128 ~ 127 时 `==` 会出错）。

## 5. HashSet 自动去重

```java
import java.util.HashSet;

HashSet<Integer> set = new HashSet<>();
set.add(5);
set.add(5);                 // 加不进去，已存在
set.add(3);

System.out.println(set.size());        // 2
System.out.println(set.contains(5));   // true
set.remove(5);
for (int x : set) System.out.println(x);   // 遍历（顺序不保证）
```

- **不能重复**：`add` 已存在的元素不报错，只是不重复添加
- **无序**：取出来和放进去的顺序不一定一样
- 常用：`add / remove / contains / size / isEmpty / clear`

## 6. HashMap 键值对

```java
import java.util.HashMap;
import java.util.Map;

HashMap<String, Integer> map = new HashMap<>();
map.put("apple", 3);
map.put("banana", 5);
map.put("apple", 10);              // 同一个 key 会覆盖旧值

System.out.println(map.get("apple"));        // 10
System.out.println(map.get("pear"));         // null（不存在）
System.out.println(map.containsKey("apple")); // true
System.out.println(map.size());              // 2
map.remove("banana");
```

最好用的方法：**`getOrDefault`**（做计数时不用先判断 key 在不在）：

```java
map.getOrDefault("pear", 0)    // 有就返回它的值，没有就返回 0
```

遍历的两种方式：

```java
for (String key : map.keySet()) {               // 只遍历 key
    System.out.println(key + " -> " + map.get(key));
}

for (Map.Entry<String, Integer> e : map.entrySet()) {   // 同时拿 key 和 value
    System.out.println(e.getKey() + " -> " + e.getValue());
}
```

## 7. 三个容器对比

| 容器 | 特点 | 什么时候用 |
|---|---|---|
| `ArrayList` | 有序、可重复、按位置 `get(i)` | 数据要按顺序存 |
| `HashSet` | 无序、不重复 | 去重、判断“在不在” |
| `HashMap` | 键 → 值 | 计数、查表 |

## 8. 给数字字符串排序

```java
import java.util.Collections;

ArrayList<Integer> a = new ArrayList<>();
a.add(3); a.add(1); a.add(2);

Collections.sort(a);                              // 升序：1 2 3
Collections.sort(a, Collections.reverseOrder());  // 降序：3 2 1
```

数组使用 `Arrays.sort(arr)`（来自 `java.util.Arrays`）。

## 9. 给对象排序

### 做法 A：类自己实现 `Comparable`

```java
public class Student implements Comparable<Student> {
    String name;
    int score;

    public Student(String name, int score) {
        this.name = name;
        this.score = score;
    }

    @Override
    public int compareTo(Student other) {
        return Integer.compare(this.score, other.score);   // 升序
        // return Integer.compare(other.score, this.score); // 反过来就是降序
    }

    @Override
    public String toString() { return name + ":" + score; }
}
```

`compareTo` 的返回值含义：**负数 = 排前面；0 = 一样；正数 = 排后面**（和 C++ 的 `operator<` 思路一样）。

```java
ArrayList<Student> list = new ArrayList<>();
list.add(new Student("小明", 90));
list.add(new Student("小红", 85));
Collections.sort(list);        // 能比了，因为 Student 实现了 Comparable
```

### 做法 B：排序时传入比较规则（`Comparator`，更常用）

```java
list.sort((x, y) -> y.score - x.score);            // 按分数从高到低
list.sort((x, y) -> x.name.compareTo(y.name));     // 按名字字典序
```

`(x, y) -> ...` 是 **Lambda 表达式**，相当于 C++ 的匿名函数：

```cpp
sort(list.begin(), list.end(), [](const Student& x, const Student& y) {
    return x.score > y.score;
});
```

Java 里 `list.sort((x, y) -> y.score - x.score);` 一行就能完成。

## 10. 异常 try-catch

C++ 里 `10 / 0` 的结果没有定义，程序常常直接崩溃；在 Java 里更常见的是**程序抛出一个异常对象**——包含错误类型和一句描述。如果没人接住，程序终止并打印一长串红色堆栈信息。

异常处理就是提前告诉程序：“这段代码可能出事，出事了我怎么办。”

```java
try {
    // 可能出错的代码
} catch (异常类型 e) {
    // 出错了，就在这里处理
} finally {
    // 不管出没出错都会执行（收尾用）
}
```

例子：

```java
Scanner sc = new Scanner(System.in);
int a = sc.nextInt();
int b = sc.nextInt();

try {
    System.out.println(a / b);
} catch (ArithmeticException e) {
    System.out.println("除以 0 了：" + e.getMessage());
}
```

常见的内置异常：

| 异常类型 | 什么时候出现 |
|---|---|
| `ArithmeticException` | 整数除以 0 |
| `NullPointerException` | 对 `null` 调方法/字段（最常见） |
| `ArrayIndexOutOfBoundsException` | 数组下标越界 |
| `NumberFormatException` | `Integer.parseInt("abc")` |
| `InputMismatchException` | `Scanner` 读到的类型不对 |
| `ClassCastException` | 类型强转失败 |

## 11. 多个 catch 与 throw 和 throws

```java
try {
    int x = Integer.parseInt(s);
    System.out.println(10 / x);
} catch (NumberFormatException e) {
    System.out.println("不是数字");
} catch (ArithmeticException e) {
    System.out.println("除数不能为 0");
} catch (Exception e) {                  // 兜底：上面没接住的全归它
    System.out.println("其他错误：" + e);
}
```

按**从具体到宽泛**排；如果 `Exception` 写在最前面，后面的 catch 会“不可达”直接编译报错。

- **`throw`**：主动抛出一个异常（语句）

```java
if (age < 0) throw new IllegalArgumentException("年龄不能为负数");
```

- **`throws`**：方法签名上“预告”可能抛什么异常

```java
public void readFile() throws IOException { ... }
```

- **checked vs unchecked**：`RuntimeException` 及其子类（如 `ArithmeticException`）是 unchecked，可 try 可不 try；`IOException` 这类是 checked，**编译器强制**你 try-catch 或 throws。
- `e.printStackTrace();` 打印完整堆栈，调试用。

## 12. 自定义异常

```java
public class AgeException extends Exception {
    public AgeException(String message) {
        super(message);              // 把错误信息交给父类
    }
}
```

```java
public static void setAge(int age) throws AgeException {
    if (age < 0 || age > 150) {
        throw new AgeException("年龄不合法: " + age);
    }
    System.out.println("年龄设置为 " + age);
}

public static void main(String[] args) {
    try {
        setAge(-5);
    } catch (AgeException e) {
        System.out.println(e.getMessage());   // 年龄不合法: -5
    }
}
```

> `extends Exception` 是 checked（调用处必须处理）；`extends RuntimeException` 是 unchecked（可以不处理）。

## 13. 易错点（练习里踩过的）

| 错误 | 正确做法 |
|---|---|
| `itn sum = 0;` | 拼写 `int` |
| `while (String s = sc.next().equals("end"))` | `equals` 返回 boolean；`while` 条件里不能声明变量 → `while (true) { String s = sc.next(); if (s.equals("end")) break; ... }` |
| `ss.reversed();` | Java 21 的 `reversed()` 返回反序视图、不改原表 → 用 `Collections.reverse(ss);` |
| 算完 `sum`/`max` 忘了输出 | 加 `System.out.println(...)` |
| `int max = 0;` | 输入全为负数时错 → `Integer.MIN_VALUE` |
| 变量名 `List` 首字母大写 | 小写 `list`，避免和接口 `List` 撞名 |
| `Integer` 用 `==` 比 | 用 `.equals()`（-128~127 之外会错） |
| `list.sort((x, y) -> y.score - x.score)` | 分数极大时可能溢出 → `Integer.compare(y.score, x.score)` 更稳 |
