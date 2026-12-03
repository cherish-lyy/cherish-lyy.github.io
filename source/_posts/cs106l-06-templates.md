---
title: CS106L 06 · 模板（Templates）
date: 2026-12-04 15:00:00
tags: [CS106L, C++]
categories: [CS 自学, CS106L]
---

这是 CS106L 模板部分的完整笔记（修订版）：为什么需要模板、函数模板与类模板、类型推导与实例化过程，以及实战中容易踩的坑。

<!-- more -->


> 修订说明：★ = 新补充，⚠️ = 原笔记错误已改正。

<a id="toc"></a>

## 目录

- [1. 为什么需要模板？](#s1)
- [2. 关键步骤：把类型换成 T](#s2)
- [3. 语法拆解](#s3)
- [4. 怎么用：两种调用方式](#s4)
- [5. 真实的坑：字符串字面量](#s5)
- [6. 模板是“编译期”的东西](#s6)
- [7. 为什么模板叫“泛型编程”](#s7)
- [8. 本部分小结](#s8)
- [9. 接下来回答一个问题](#s9)
- [10. 起点：最具体的版本](#s10)
- [11. 拆掉假设 1：元素类型](#s11)
- [12. 拆掉假设 2：容器类型](#s12)
- [13. 拆掉假设 3：改用迭代器](#s13)
- [14. 拆掉假设 4：不传容器，传“区间”](#s14)
- [15. 为什么加 const&](#s15)
- [16. 什么是隐式接口](#s16)
- [17. 参数名字不会“强制”任何事](#s17)
- [18. 模板的工程限制：定义要可见](#s18)
- [19. 补充：多个模板参数](#s19)
- [20. 补充：模板报错怎么读](#s20)
- [21. 补充：常见错误表](#s21)
- [22. 补充：练习](#s22)
- [23. 修订记录](#s23)

---

<a id="s1"></a>

## 1. 为什么需要模板？

先看一个"只能处理 int"的函数：

```cpp
#include <utility>

std::pair<int, int> myMinMax(int a, int b) {
    if (a < b) return {a, b};
    return {b, a};
}
```

**返回 `{较小值, 较大值}`。**

```cpp
auto r = myMinMax(3, 8);
// r.first = 3, r.second = 8
```

**但这个函数只对 `int` 有效。**

```cpp
myMinMax(8.3, 7.5);
// double 会被悄悄转成 int → 3 和 7 比较 → 结果是错的
```

### 最直接的办法：重载

```cpp
std::pair<int, int>                 myMinMax(int a, int b);
std::pair<double, double>           myMinMax(double a, double b);   // ⚠️ 原笔记少了逗号
std::pair<std::string, std::string> myMinMax(std::string a, std::string b);
```

**能用，但明显有问题：**

```cpp
std::pair<int, int> myMinMax(int a, int b) {
    if (a < b) return {a, b};
    return {b, a};
}

std::pair<double, double> myMinMax(double a, double b) {
    if (a < b) return {a, b};
    return {b, a};
}

std::pair<std::string, std::string> myMinMax(std::string a, std::string b) {
    if (a < b) return {a, b};
    return {b, a};
}
```

**三份代码，除了类型名，一个字都不差。**

> 老师说：**它们是冗余的（redundant）。**

---

<a id="s2"></a>

## 2. 关键步骤：把类型换成 `T`

```cpp
std::pair<T, T> myMinMax(T a, T b) {
    if (a < b) return {a, b};
    return {b, a};
}
```

**然后把 `T` 声明成"待定类型"：**

```cpp
template <typename T>
std::pair<T, T> myMinMax(T a, T b) {
    if (a < b) return {a, b};
    return {b, a};
}
```

**这就是函数模板。**

---

<a id="s3"></a>

## 3. 语法拆解

```cpp
template <typename T>
//  ↑        ↑
// 关键字   类型参数（名字随便起）

std::pair<T, T> myMinMax(T a, T b) { ... }
```

⚠️ 原笔记把 `template` 拼成了 `tempalte`。

| 部分 | 意思 |
|---|---|
| `template` | 下面这个东西是模板 |
| `typename T` | 我用一个待定的类型，先叫它 `T` |
| 函数里的 `T` | 占位符，等调用时确定 |

**`typename` 和 `class` 在这里完全等价：**

```cpp
template <typename T>   // ✅ 常用
template <class T>      // ✅ 一样的意思（不是"类"的意思）
```

⚠️ **`T` 不是一个真实类型。** 在没人调用它之前，编译器不知道 `T` 是什么。

⭐ **补充：`template` 行只作用于"紧跟着的那一个函数"。**

```cpp
template <typename T>
T f(T a) { ... }        // ← 只有 f 是模板

T g(T a) { ... }        // ❌ 这里 T 不存在，编译错误
```

---

<a id="s4"></a>

## 4. 怎么用：两种调用方式

### 4.1 隐式（让编译器自己推断）

```cpp
auto a = myMinMax(3, 8);                                  // int
auto b = myMinMax(8.3, 7.5);                              // double
auto c = myMinMax(std::string("b"), std::string("a"));    // string
```

**编译器做的事：**

```
myMinMax(3, 8)
 → 参数是 int, int
 → 推断 T = int
 → 生成 int 版：std::pair<int,int> myMinMax(int, int)
```

### 4.2 显式（自己指定类型）

```cpp
auto d = myMinMax<double>(8.3, 7.5);
//                    ↑ 明确告诉它 T = double
```

**语法：`函数名<类型>(参数)`**

```cpp
std::vector<int> v;               // vector 也是模板
std::map<std::string, int> m;
```

**尖括号里就是"给模板填空"。**

---

<a id="s5"></a>

## 5. ⚠️ 真实的坑：字符串字面量

```cpp
myMinMax("banana", "apple");                 // ❌ 结果是错的
myMinMax<std::string>("banana", "apple");    // ✅ 正确
```

### 为什么

`"banana"` 的类型不是 `std::string`，而是：

```cpp
const char[7]        // C 风格字符串（字符数组）
```

**传给模板时，数组会退化成指针：**

```cpp
const char*
```

**于是 `T = const char*`，而 `a < b` 比较的是两个内存地址，不是字符串内容。**

**所以必须显式指定 `T = std::string`。**

> 模板"隐式推导"的典型陷阱：**编译器只按类型推断，不做你期望的转换。**

---

<a id="s6"></a>

## 6. 模板是"编译期"的东西

**关键理解：模板不是运行时机制。**

```cpp
myMinMax(3, 8);        // int 版
myMinMax(8.3, 7.5);    // double 版
```

**编译时，编译器根据你调用过的类型，分别"生成"出真实函数：**

```cpp
std::pair<int, int>       myMinMax<int>(int, int);
std::pair<double, double> myMinMax<double>(double, double);
```

**这叫实例化（instantiation）。**

| 阶段 | 发生什么 |
|---|---|
| 编译期 | 根据调用生成具体函数、做类型检查 |
| 运行期 | 和普通函数一样，没有额外开销 |

**所以模板的代价在编译时间，不在运行时间。**

---

<a id="s7"></a>

## 7. 为什么模板叫"泛型编程"

```
程序范式
├── 过程式（procedural）     C：一条条指令
├── 面向对象（OOP）          Java：类、对象
└── 泛型（generic）          C++ 的强项：一份代码适配多种类型   ← 这里
```

**泛型 = 写代码时不绑定具体类型，使用时再确定。**

**一份 `myMinMax`，`int`、`double`、`string`、自定义 `struct` 全都能用。**

---

<a id="s8"></a>

## 8. 本部分小结

> **模板 = 把"类型"变成参数。**
> **写法：`template <typename T>` + 把具体类型换成 `T`。**
> **调用时编译器自动推断，也可以显式写 `<double>`。**
> **它在编译期生成多份函数，运行期没有额外开销。**

---

<a id="s9"></a>

## 9. 接下来回答一个问题

> **一份"只能数 `vector<int>` 里某个数出现几次"的代码，怎么一步步变成"任何容器、任何类型都能数"？**

**这个方法叫 concept lifting（概念提升）：**

```
先写出最具体的版本
   ↓
逐个问：这个假设真的必要吗？
   ↓
去掉一个假设 → 测试 → 再去掉下一个
   ↓
最后得到最通用的版本
```

---

<a id="s10"></a>

## 10. 起点：最具体的版本

```cpp
int count(const std::vector<int>& v, int value) {
    int n = 0;
    for (int i = 0; i < v.size(); ++i) {   // ⚠️ 原笔记写成了 itn
        if (v[i] == value) ++n;
    }
    return n;
}
```

**它藏了 4 个假设：**

| # | 假设 | 真的必要吗 |
|---|---|---|
| 1 | 元素必须是 `int` | ❌ |
| 2 | 容器必须是 `vector` | ❌ |
| 3 | 容器必须有 `size()` 和 `[]` | ❌ `set`/`map` 没有 |
| 4 | 必须从头数到尾 | ❌ 有时只想数一半 |

**concept lifting = 一个一个拆掉它们。**

---

<a id="s11"></a>

## 11. 拆掉假设 1：元素类型

⚠️ **原笔记漏了 `template` 那一行，代码不能编译。** 正确写法：

```cpp
template <typename T>
int count(const std::vector<T>& v, const T& value) {
    int n = 0;
    for (int i = 0; i < v.size(); ++i) {
        if (v[i] == value) ++n;
    }
    return n;
}
```

**现在能用了：**

```cpp
count(std::vector<int>{1,2,1}, 1);              // ✅
count(std::vector<double>{1.5,2.5}, 1.5);       // ✅
count(std::vector<std::string>{"a","b"}, "a");  // ⚠️ 见下
```

**最后一行：** `"a"` 是 `const char*`，而 `T` 已被推成 `std::string` → 类型不一致。

**修法：**

```cpp
count<std::string>(v, "a");
// 或
count(v, std::string("a"));
```

### 新的隐含要求

**`T` 必须支持 `==`。**

```cpp
struct Point { int x, y; };     // 没写 operator==
std::vector<Point> v;
count(v, Point{1,2});           // ❌ 编译错误
```

> 模板不检查"你传的类型支不支持这些操作"，它只在**实例化**时才发现。
> 这就是**隐式接口**（implicit interface）。

---

<a id="s12"></a>

## 12. 拆掉假设 2：容器类型

```cpp
template <typename Container>
int count(const Container& c, /* 元素类型怎么写？ */)
```

**问题：怎么表示"容器里的元素类型"？**

### 写法（进阶，先了解）

```cpp
template <typename Container>
int count(const Container& c,
          const typename Container::value_type& value) {
//              ↑ 依赖类型，必须写 typename
    ...
}
```

- 每个标准容器都提供 `value_type`
- `vector<int>::value_type` 就是 `int`

**先记住有这种写法就行。**

### 但还有更大的问题

`size()` 和 `[]` 不是所有容器都有：

```cpp
std::set<int> s{1,2,3};
s[0];        // ❌ set 没有下标
s.size();    // ✅
```

**所以"按下标循环"这条路走不通。**

---

<a id="s13"></a>

## 13. 拆掉假设 3：改用迭代器

**这正是迭代器存在的意义：统一的遍历接口。**

```cpp
template <typename Container, typename T>
int count(const Container& c, const T& value) {
    int n = 0;
    for (auto it = c.begin(); it != c.end(); ++it) {
        if (*it == value) ++n;
    }
    return n;
}
```

**现在 `vector`、`set`、`list` 全都能用。**

> 对 `map` 来说，`*it` 是 `pair`，要比较 `it->second`。
> 遍历方式统一了，但"元素是什么"仍然不同。

---

<a id="s14"></a>

## 14. 拆掉假设 4：不传容器，传"区间"

**现在函数还绑死在"整个容器"上。** 想数"后半段"呢？

```cpp
template <typename Iterator, typename T>
int count(Iterator first, Iterator last, const T& value) {
    int n = 0;
    for (auto it = first; it != last; ++it) {
        if (*it == value) ++n;
    }
    return n;
}
```

**用法：**

```cpp
std::vector<int> v{1,2,1,3,1};

count(v.begin(), v.end(), 1);          // 3
count(v.begin() + 2, v.end(), 1);      // 2
count(v.begin(), v.begin() + 2, 1);    // 1
```

**这就是 `std::count` 的真实签名：**

```cpp
std::count(first, last, value)
```

**你已经从头推导出来了。**

---

<a id="s15"></a>

## 15. 为什么加 `const&`

```cpp
int count(const Container& c, const T& value)
```

| 写法 | 后果 |
|---|---|
| `Container c` | 复制整个容器（可能几百万个元素） |
| `Container& c` | 不复制，但**不能接收 const 容器** |
| `const Container& c` | 不复制 + 能接收 const ✅ |

> 去掉 `const`，功能反而**变窄**。

---

<a id="s16"></a>

## 16. 什么是隐式接口

**模板不声明"我需要什么操作"，它只在本体里直接用。**

```cpp
template <typename T>
T maxOf(T a, T b) {
    return (a < b) ? b : a;      // 用了 <
}
```

**隐含要求：`T` 必须支持 `operator<`，但签名里没写。**

```cpp
struct NoLess { };
NoLess x, y;
maxOf(x, y);      // ❌ 一堆看不懂的模板报错
```

**代价：**

| 问题 | 结果 |
|---|---|
| 要求没写出来 | 调用者不知道要满足什么 |
| 错误在实例化时才暴露 | 报错又长又难懂 |
| 报错位置 | 常指向标准库深处 |

**C++20 的解法：`concepts`**

```cpp
template <typename T>
requires std::totally_ordered<T>
T maxOf(T a, T b) { ... }
```

> 现在知道有这回事就行，后面会讲。

---

<a id="s17"></a>

## 17. 参数名字不会"强制"任何事

```cpp
template <typename Iterator, typename T>
int count(Iterator first, Iterator last, const T& value)
```

**`Iterator` 只是我起的名字，编译器不会检查它真的是迭代器。**

```cpp
count(1, 2, 3);    // 语法上能过，进函数体才炸
```

**名字只是给人看的注释。** C++20 的 `concepts` 才让它变成真约束。

---

<a id="s18"></a>

## 18. ⚠️ 模板的工程限制：定义要可见

**模板在编译期实例化，编译器必须看到函数体。**

```cpp
// count.h
template <typename Iterator, typename T>
int count(Iterator first, Iterator last, const T& value);   // ❌ 只有声明

// count.cpp
template <typename Iterator, typename T>
int count(...) { ... }                                       // 定义看不见
```

**调用方会链接失败。**

**惯例：模板的定义放在头文件里（header-only）。**

> 这就是为什么 STL 的头文件都那么大——里面全是实现。

---

<a id="s19"></a>

## 19. ★ 补充：多个模板参数

**有时一个类型参数不够用。**

```cpp
template <typename T, typename U>
bool sameValue(T a, U b) {
    return a == b;
}
```

**使用：**

```cpp
sameValue(1, 1.0);        // T=int, U=double
sameValue("a", std::string("a"));   // T=const char*, U=string → 可能出错
```

**注意：类型不同不代表能直接比较**，仍然要求支持 `==`。

### `std::pair` 就是两个类型参数

```cpp
std::pair<int, std::string>        // 两个不同的类型
std::map<std::string, int>         // 两个类型参数
```

**尖括号里有几个类型，就说明这个模板有几个"空"。**

---

<a id="s20"></a>

## 20. ★ 补充：模板报错怎么读

**一次可能报几十行。只看三处：**

```
error: no match for 'operator==' ...
   ↑ ① 什么操作失败了

note: in instantiation of 'count<...>' [with T = Point]
   ↑ ② 哪个模板、什么类型

note: required from here
      main.cpp:42:5    ← ③ 你自己的哪一行
```

**规则：**

> **在几百行报错里，找 `main.cpp` 的行号。**
> 其他都来自标准库内部，跟你无关。

---

<a id="s21"></a>

## 21. ★ 补充：常见错误表

| ❌ 错误 | ✅ 正确 | 原因 |
|---|---|---|
| `tempalte` | `template` | 拼写 |
| `pair<double double>` | `pair<double, double>` | 少逗号 |
| `for(itn i...)` | `for(int i...)` | 拼写 |
| 少了 `template <typename T>` 行 | 加上 | 没有那行 `T` 不存在 |
| `myMinMax(3, 8.5)` | `myMinMax<double>(3, 8.5)` | 两个参数类型不一致 |
| `myMinMax("a","b")` | `myMinMax<std::string>(...)` | 推导成 `const char*` |
| 模板定义放 `.cpp` | 放头文件 | 实例化需要看到定义 |
| 以为 `Iterator` 名字有约束 | 没有，只是名字 | C++20 concepts 才行 |

---

<a id="s22"></a>

## 22. ★ 补充：练习

1. 写 `myMax`，返回两者较大值，用 `int` / `double` / `std::string` 各调用一次。
2. 写 `mySwap(T& a, T& b)`，交换两个值。
3. 写 `printAll(const Container& c)`，用迭代器遍历并打印。
4. 解释：`count(1, 2, 3)` 为什么编译不过？错误什么时候出现？
5. 解释：为什么 `myMinMax("apple", "banana")` 得到的结果是错的？

---

<a id="s23"></a>

## 23. 修订记录

### 真错误

| 位置 | 原文 | 改为 |
|---|---|---|
| 1 | `std::pair<double double>` | `std::pair<double, double>` |
| 3 | `tempalte` | `template` |
| 10 | `for(itn i = 0; ...)` | `for(int i = 0; ...)` |
| 11 | 缺少 `template <typename T>` 行 | 补上（否则不能编译） |
| 11 | 代码块没有声明就直接用 `T` | 同上 |

### 补充内容

1. `template` 只作用于紧跟的一个函数
2. 多个模板参数（`template <typename T, typename U>`）
3. 模板报错的三处关键信息
4. 常见错误表（8 条）
5. 5 道练习
