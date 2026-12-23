---
title: CS106L 12 · 特殊成员函数（Special Member Functions）
date: 2026-12-23 20:41:00
tags: [CS106L, C++]
categories: [CS 自学, CS106L]
---

这是 CS106L 特殊成员函数部分的完整笔记（整理版）：构造函数、拷贝控制、移动语义与析构时机。

<!-- more -->


> 范围：构造、拷贝构造、拷贝赋值、析构、浅拷贝 / 深拷贝、Rule of Three / Five / Zero、`= default` / `= delete`
> 用法：每节末尾点「⬆ 返回目录」回到目录
> 说明：本版修正了原笔记中的笔误和错代码（`StirngVector`、`NonCoyable`、拷贝赋值里的 `std::copy` 参数、Demo 里错误的 `return *this` 等）

<a id="toc"></a>

## 目录

- [1. 什么是特殊成员函数](#s1)
- [2. 四个函数什么时候被调用](#s2)
- [3. 默认构造不是永远都有](#s3)
- [4. 为什么必须学这四个](#s4)
- [5. 四个函数总表 + 析构函数](#s5)
- [6. 内存：栈与堆](#s6)
- [7. 复制对象时，指针里的地址会被复制吗](#s7)
- [8. 拷贝构造 vs 拷贝赋值](#s8)
- [9. 默认拷贝为什么是浅拷贝](#s9)
- [10. 手写拷贝构造](#s10)
- [11. 手写拷贝赋值](#s11)
- [12. Rule of Three / Five / Zero](#s12)
- [13. `= default` 与 `= delete`](#s13)
- [14. private 函数的作用](#s14)
- [15. 四个函数的自动生成条件](#s15)
- [16. 完整可运行例子：StringVector](#s16)
- [17. 拷贝省略（RVO）](#s17)
- [18. 易错清单](#s18)
- [19. 自测题](#s19)
- [20. 一句话总结](#s20)

---

<a id="s1"></a>

## 1. 什么是特殊成员函数

### 普通成员函数

你写才有，不写没有。

```cpp
class Dog {
public:
    void bark() { std::cout << "woof\n"; }
};
```

### 特殊成员函数

**你不写，编译器替你写。**

```cpp
struct Point {
    int x;
    int y;
};
```

你一个字都没写，编译器在背后补了四个函数：

| # | 函数 | 编译器补的长相 |
|---|---|---|
| 1 | 默认构造函数 | `Point()` |
| 2 | 拷贝构造函数 | `Point(const Point& other)` |
| 3 | 拷贝赋值运算符 | `Point& operator=(const Point& other)` |
| 4 | 析构函数 | `~Point()` |

“特殊”有两层意思：

1. 自动生成。
2. 有固定的默认行为。

C++11 又加了两个（L13 讲）：

| # | 函数 |
|---|---|
| 5 | 移动构造函数 |
| 6 | 移动赋值运算符 |

[⬆ 返回目录](#toc)

---

<a id="s2"></a>

## 2. 四个函数什么时候被调用

```cpp
Point a{1, 2};   // 聚合初始化：直接把 1、2 放进 x、y
Point b = a;     // 拷贝构造：b 刚出生，用 a 初始化
Point c;         // 默认构造：c 刚出生，没有参数
c = a;           // 拷贝赋值：c 已经存在，把 a 抄进去
```

程序结束时，`a`、`b`、`c` 各调用一次析构函数。

> 注意：`Point a{1, 2};` 严格说是**聚合初始化**，不是调用构造函数。
> `Point` 没有用户写的构造函数，所以可以这样写。

[⬆ 返回目录](#toc)

---

<a id="s3"></a>

## 3. 默认构造不是永远都有

```cpp
class Fraction {
public:
    Fraction(int n, int d) { ... }   // 你自己写了构造函数
};

Fraction f;   // ❌ 报错：没有默认构造函数
```

规则：

> **你只要自己写了任何一个构造函数，默认构造就不再自动生成。**

但拷贝构造、拷贝赋值、析构，**仍然会自动生成**。

[⬆ 返回目录](#toc)

---

<a id="s4"></a>

## 4. 为什么必须学这四个

因为默认版本有时候是错的。

- `Point` 只有两个 `int` → 默认版本完全正确，什么都不用写。
- 类里如果有“自己 `new` 出来的数组” → 默认拷贝会出事。

[⬆ 返回目录](#toc)

---

<a id="s5"></a>

## 5. 四个函数总表 + 析构函数

### 总表

| 函数 | 什么时候被调用 | 默认版做什么 |
|---|---|---|
| 默认构造 `Point()` | 创建对象，没给参数 | 对 `int` 等内置成员不初始化，值不确定 |
| 拷贝构造 `Point(const Point&)` | 用另一个同类对象创建新对象 | 逐成员复制 |
| 拷贝赋值 `Point& operator=(const Point&)` | 两个对象都已存在，用 `=` | 逐成员赋值 |
| 析构 `~Point()` | 对象销毁时 | 什么都不做（不释放指针） |

> 默认拷贝赋值是“逐成员赋值”，不是“先清空自己”。
> 只有自己管理资源的类，手写赋值时才需要先释放旧资源。

### 一句话区分

| | 有原料吗 | 例子 |
|---|---|---|
| 默认构造 | 没有，从零造 | `Demo a;` |
| 拷贝构造 | 有，照着另一个造 | `Demo b = a;`、`Demo c(a);` |
| 拷贝赋值 | 有，但自己已经存在 | `c = a;` |

比喻：

- 默认构造 = 买一本空白笔记本
- 拷贝构造 = 照着别人的笔记本复印一本新的
- 拷贝赋值 = 你已经有一本，把内容擦掉，抄成别人的

### 判断口诀

> **这一行有没有“新生”一个对象？**

```text
新生 + 没参数        → 默认构造
新生 + 用另一个对象  → 拷贝构造
不新生 + 用 =        → 拷贝赋值
```

注意：`Demo b = a;` 虽然长得像赋值，但 `b` 是刚出生的，所以是**拷贝构造**。

### 析构函数是干什么的

#### 什么时候调用

对象生命结束的时候：

- 离开作用域（`{}` 结束）
- `delete` 一个堆对象
- 程序结束时的全局 / 静态对象

```cpp
{
    Demo a;
    Demo b;
}   // b 先析构，a 后析构（后创建的先销毁）
```

#### 默认版做什么

**什么都不做。**

```cpp
struct HasPtr {
    int* p;
};

{
    HasPtr h;
    h.p = new int[100];
}   // 默认析构不会 delete[]，内存泄漏
```

所以：

- `Fraction`（两个 `int`）→ 不用写析构。
- 自己 `new` 了数组的类 → 必须自己写 `delete[]`。

#### 两个常见误解

| 误解 | 真相 |
|---|---|
| 析构函数负责“删除对象” | 它只是对象临死前执行的清理函数；内存回收是另一回事 |
| 默认析构会释放指针 | 不会。它连指针指向什么都不管 |

### 修正后的完整 Demo

```cpp
#include <iostream>

struct Demo {
    Demo() {
        std::cout << "默认构造\n";
    }
    Demo(const Demo&) {
        std::cout << "拷贝构造\n";
    }
    Demo& operator=(const Demo&) {
        std::cout << "拷贝赋值\n";
        return *this;
    }
    ~Demo() {
        std::cout << "析构\n";
    }
};

int main() {
    Demo a;        // 默认构造
    Demo b = a;    // 拷贝构造
    Demo c(a);     // 拷贝构造
    c = a;         // 拷贝赋值
}                  // c、b、a 依次析构
```

输出：

```text
默认构造
拷贝构造
拷贝构造
拷贝赋值
析构
析构
析构
```

> 原笔记里写成了“拷贝赋值”打印在拷贝构造里，还写了 `return *this;`，那是错的。
> 构造函数没有返回值，不能 `return *this`。

[⬆ 返回目录](#toc)

---

<a id="s6"></a>

## 6. 内存：栈与堆

### 内存是什么

一排带编号的格子，每格 1 字节：

```text
地址:  1000  1001  1002  1003
内容:  [  ]  [  ]  [  ]  [  ]
```

- 地址 = 格子的编号
- 变量 = 占一个或几个格子
- 指针 = 一个存“地址编号”的变量

```cpp
int x = 10;      // 假设 x 在 1000
int* p = &x;     // p 里存 1000
```

```text
地址 1000: [10]     ← x
地址 2000: [1000]   ← p
```

### 程序运行时，内存分成几块

```text
┌─────────────────────┐
│      栈 stack        │  ← 局部变量、函数调用
├─────────────────────┤
│                     │
│      堆 heap         │  ← new 出来的东西
│                     │
├─────────────────────┤
│   全局 / 静态变量     │
├─────────────────────┤
│      代码区          │  ← 机器指令
└─────────────────────┘
```

### 栈：自动的，函数一返回就收回

每调用一个函数，就在栈顶放一块空间，叫**栈帧**。

栈帧里放：参数、局部变量、返回地址。

```cpp
void g() { int y = 20; }
void f() { int x = 10; g(); }
```

```text
调用 f：      [x=10]
f 调用 g：    [y=20][x=10]
g 返回：      [x=10]
f 返回：      （空）
```

**为什么快：** 回收栈帧只是把栈顶标记挪一下，不擦数据。

**也正因为不擦除**，局部变量没初始化时是垃圾值。

**两个后果：**

1. 函数返回后局部变量就没了 → 不能返回局部变量的引用。

```cpp
int& bad() {
    int x = 5;
    return x;   // ❌ 悬空引用
}
```

2. 栈很小（通常 1–8 MB）→ 大数组会栈溢出。

```cpp
int arr[10'000'000];   // ❌ 很可能栈溢出
```

### 堆：手动申请、手动归还

```cpp
int* p = new int(20);
```

1. 分配器在堆里找一块空位。
2. 返回地址。
3. 你把地址存进 `p`。

```text
栈                          堆
┌────────────┐
│ p = 0x5000 │──────────> 0x5000: [20]
└────────────┘
```

```cpp
delete p;
```

`delete` 做两件事：

1. 调用对象的析构函数。
2. 把内存还给分配器。

不 `delete` → 内存泄漏。

**为什么堆慢：** 找空位、记录占用、处理碎片，比“挪标记”复杂。

**堆的好处：**

- 大小运行时决定。
- 比栈大得多。
- 生命周期由你控制，可以跨函数存活。

### 完整走一遍

```cpp
void f() {
    int x = 10;              // ①
    int* p = new int(20);    // ②
    std::cout << *p;         // ③
    delete p;                // ④
}                            // ⑤
```

| 步骤 | 栈 | 堆 |
|---|---|---|
| ① | `x = 10` | — |
| ② | `p = 0x5000` | `0x5000: 20` |
| ③ | 读 `*p` → 20 | 20 还在 |
| ④ | `p` 还在 | 20 被销毁，内存归还 |
| ⑤ | `x`、`p` 随栈帧消失 | 已归还 |

> `p` 自己从来没被 `delete`，它只是随栈帧消失。
> `delete p` 销毁的是它指向的堆对象。

### 为什么栈对象自动析构，堆对象不会

栈对象：

```cpp
{
    Fraction a(1, 2);
}   // 编译器在这里插入 a.~Fraction()
```

编译器知道 `a` 在这个栈帧里。

堆对象：

```cpp
Fraction* p = new Fraction(1, 2);
```

编译器只看到一个指针，不知道它是不是唯一指向那块内存，也不知道你还要不要用。

必须你说：

```cpp
delete p;   // 这里才会调用 ~Fraction()
```

[⬆ 返回目录](#toc)

---

<a id="s7"></a>

## 7. 复制对象时，指针里的地址会被复制吗

**会。而且只复制地址，不复制地址指向的东西。**

### 最小例子

```cpp
int* p = new int(5);
int* q = p;
```

```text
栈                          堆
┌────────────┐
│ p = 0x5000 │──────┐
├────────────┤      ├──> 0x5000: [5]
│ q = 0x5000 │──────┘
└────────────┘
```

```cpp
*q = 9;
std::cout << *p;   // 9
```

**复制指针 = 复制门牌号，不是复制房子。**

### 放到对象上

```cpp
StringVector v;
v.elems_ = new std::string[10];

StringVector w = v;   // 默认拷贝
```

默认拷贝把每个成员的值抄过去：

```text
v.elems_ = 0x5000
w.elems_ = 0x5000   ← 只抄了地址
```

数组没有被复制，两个对象指向同一块。

### 为什么编译器不替你复制

它不知道：

- 指针指向一个对象还是数组？
- 数组多长？
- 这个类拥不拥有这块内存？
- 你想共享还是各有一份？

有些类故意共享（比如 `shared_ptr`），编译器不能替你做决定。

[⬆ 返回目录](#toc)

---

<a id="s8"></a>

## 8. 拷贝构造 vs 拷贝赋值

### 一句话区别

| | 干什么 | 比喻 |
|---|---|---|
| 拷贝构造 | 用旧对象**造一个新对象** | 拿一块空地，照着样板房盖一栋新的 |
| 拷贝赋值 | 把旧对象的内容**覆盖**到已存在的对象上 | 你已有一栋房，先拆掉，再照着样板房重盖 |

### 判断法

| 代码 | 对象状态 | 调用 |
|---|---|---|
| `T b(a);` | `b` 刚出生 | 拷贝构造 |
| `T b = a;` | `b` 刚出生 | **拷贝构造** |
| `b = a;`（`b` 已存在） | `b` 早就活着 | 拷贝赋值 |
| `void f(T x); f(a);` | 形参 `x` 刚出生 | 拷贝构造 |
| `return local;` | 返回值对象刚出生 | 拷贝构造 |

最容易错的是第二行：`T b = a;` 长得像赋值，其实是拷贝构造。

### 拷贝构造的职责

对象是全新的，成员还没初始化。三件事：

1. 初始化普通成员（用初始化列表）。
2. 给指针成员分配新内存。
3. 把原对象的内容复制过去。

```cpp
StringVector(const StringVector& other)
    : elems_(new std::string[other.allocated_]),
      logical_(other.logical_),
      allocated_(other.allocated_)
{
    std::copy(other.elems_, other.elems_ + other.logical_, elems_);
}
```

它不需要释放任何旧资源，因为新对象本来就没有资源。

### 拷贝赋值的职责

对象已经存在，可能已经拿着资源。五件事：

1. 检查自赋值（`a = a`）。
2. 释放自己的旧资源。
3. 按对方大小分配新资源。
4. 复制内容。
5. 返回 `*this`。

```cpp
StringVector& operator=(const StringVector& other) {
    if (this == &other) return *this;   // ① 自赋值

    delete[] elems_;                     // ② 拆旧房

    elems_ = new std::string[other.allocated_];  // ③ 盖新房
    logical_ = other.logical_;           // ④ 复制大小
    allocated_ = other.allocated_;

    std::copy(other.elems_, other.elems_ + other.logical_, elems_);  // ⑤

    return *this;                        // ⑥
}
```

**为什么第 ② 步必须先做：** 不释放旧数组，直接改指针，旧数组就永远找不到了 → 内存泄漏。

### 为什么拷贝赋值不能用初始化列表

```cpp
StringVector& operator=(const StringVector& other)
    : elems_(new std::string[...])   // ❌ 语法错误
```

初始化列表只在构造对象时使用。赋值时对象早就构造完了。

### 对比表

| | 拷贝构造 | 拷贝赋值 |
|---|---|---|
| 对象状态 | 新对象，成员未初始化 | 已存在，成员有值 |
| 先释放旧资源 | ❌ 不需要 | ✅ 必须 |
| 能用初始化列表 | ✅ 应该用 | ❌ 不能 |
| 返回类型 | 没有（构造函数） | `T&` |
| 自赋值风险 | 无 | 有 |
| 典型写法 | `T b = a;`、`T b(a);` | `b = a;` |

### 两个常见误会

**① `T b = a;` 是拷贝构造**

因为 `b` 是这一行刚出生的。

**② 传参、返回也会调用拷贝构造**

```cpp
void f(StringVector v);   // 传参：v 是新对象

StringVector g() {
    StringVector local;
    return local;         // 返回值对象是新对象
}
```

[⬆ 返回目录](#toc)

---

<a id="s9"></a>

## 9. 默认拷贝为什么是浅拷贝

### 两个词

| 词 | 做什么 |
|---|---|
| **浅拷贝** | 只复制成员的值；指针成员复制的是**地址** |
| **深拷贝** | 指针成员不复制地址，而是新开一块内存，把内容抄过去 |

编译器默认生成的拷贝构造和拷贝赋值，都是浅拷贝。

### 对普通成员，浅拷贝没问题

```cpp
class Fraction {
    int num_, den_;
};

Fraction a(1, 2);
Fraction b = a;   // b.num_ = 1, b.den_ = 2
```

两个 `int` 各自独立，改 `b` 不影响 `a`。

> 浅拷贝本身不是错。只有当类“拥有资源”时，浅拷贝才是错的。

### 对指针成员，浅拷贝复制的是地址

```cpp
class StringVector {
    std::string* elems_;
    size_t logical_;
    size_t allocated_;
};

StringVector v;
v.elems_ = new std::string[10];
v.logical_ = 3;

StringVector w = v;   // 默认浅拷贝
```

```text
v.elems_ = 0x5000 ──┐
                    ├──> 0x5000: [ "a" ][ "b" ][ "c" ]...
w.elems_ = 0x5000 ──┘
```

两个对象，一块内存。

### 三个后果

**后果 1：改一个，另一个也变**

```cpp
w.elems_[0] = "b";
std::cout << v.elems_[0];   // b
```

**后果 2：一方销毁，另一方悬空**

```cpp
StringVector* p = new StringVector(v);
delete p;        // 析构 delete[] 了 0x5000

std::cout << v.elems_[0];   // ❌ v.elems_ 已悬空
```

**后果 3：两个都销毁 → double free**

```cpp
{
    StringVector v;
    v.elems_ = new std::string[10];

    StringVector w = v;
}   // 作用域结束
```

析构顺序：后创建的先销毁。

| 顺序 | 对象 | 动作 | 结果 |
|---|---|---|---|
| 1 | `w` | `delete[] w.elems_` | 释放 0x5000 ✅ |
| 2 | `v` | `delete[] v.elems_` | 再次释放 0x5000 ❌ double free |

### 深拷贝长什么样

```text
浅拷贝：
v.elems_ ──┐
           ├──> 同一块
w.elems_ ──┘

深拷贝：
v.elems_ ─────> [ "a" ][ "b" ][ "c" ]
w.elems_ ─────> [ "a" ][ "b" ][ "c" ]   ← 新的一块
```

深拷贝三件事：

1. `new` 一块同样大的新内存。
2. 把内容复制过去。
3. 新对象的指针指向新内存。

一句话：

> **浅拷贝复制“地址”，深拷贝复制“东西”。**

[⬆ 返回目录](#toc)

---

<a id="s10"></a>

## 10. 手写拷贝构造

```cpp
StringVector(const StringVector& other)
    : elems_(new std::string[other.allocated_]),
      logical_(other.logical_),
      allocated_(other.allocated_)
{
    std::copy(other.elems_, other.elems_ + other.logical_, elems_);
}
```

### 函数签名

```cpp
StringVector(const StringVector& other)
```

| 部分 | 为什么 |
|---|---|
| 没有返回类型 | 它是构造函数 |
| `&` | 传引用，不复制参数 |
| `const` | 承诺不修改 `other` |
| `other` | 被拷贝的源对象 |

#### 为什么不能按值传

```cpp
StringVector(StringVector other)   // ❌
```

按值传参时，编译器要先复制一份 `other`。

复制这个动作又要调用拷贝构造函数 → 自己调自己 → 无限递归 → 栈溢出。

### 初始化列表

```cpp
: elems_(new std::string[other.allocated_]),
  logical_(other.logical_),
  allocated_(other.allocated_)
```

在进入函数体之前执行。

| 成员 | 初始化为 |
|---|---|
| `elems_` | 新分配的一块堆内存 |
| `logical_` | 和对方一样大 |
| `allocated_` | 和对方一样大 |

成员实际初始化顺序由**类里声明的顺序**决定，不是列表里写的顺序。

这里三个初始化互不依赖，但建议按声明顺序写。

### `std::copy` 那一行

```cpp
std::copy(other.elems_, other.elems_ + other.logical_, elems_);
```

| 参数 | 含义 |
|---|---|
| `other.elems_` | 源数组开头 |
| `other.elems_ + other.logical_` | 有效元素之后的位置 |
| `elems_` | 目标数组开头 |

只复制 `logical_` 个有效元素，不是 `allocated_` 个。

### 为什么能访问 `other` 的 private

```cpp
other.logical_;   // other 是另一个对象，凭什么能读？
```

因为：

> **private 是“类级别”的，不是“对象级别”的。**

同一个类的成员函数，可以访问任何同类对象的 private。

```cpp
class Box {
private:
    int secret_ = 42;
public:
    void peek(const Box& other) {
        std::cout << other.secret_;   // ✅ 同类，可以
    }
};
```

### `noexcept`

视频里老师说“必须加”，**标准并不要求**。

我们的拷贝构造里有 `new`，内存不足会抛 `std::bad_alloc`。标了 `noexcept`，异常会直接变成 `std::terminate`。

所以这个版本**不加**。

[⬆ 返回目录](#toc)

---

<a id="s11"></a>

## 11. 手写拷贝赋值

```cpp
StringVector& operator=(const StringVector& other) {
    if (this == &other) return *this;    // ① 自赋值

    delete[] elems_;                      // ② 释放旧数组

    elems_ = new std::string[other.allocated_];  // ③ 新数组
    logical_ = other.logical_;            // ④ 复制大小
    allocated_ = other.allocated_;

    std::copy(other.elems_, other.elems_ + other.logical_, elems_);  // ⑤ 复制内容

    return *this;                         // ⑥ 返回自己
}
```

> 原笔记里这一行写成了：
> `std::copy(other.elems_, other, elems_ + other.logical_, elems_);`
> 多了参数且顺序错，已修正为 `std::copy(other.elems_, other.elems_ + other.logical_, elems_);`

### ① 自赋值检查

```cpp
if (this == &other) return *this;
```

不检查会怎样：

```cpp
v = v;
```

1. `delete[] elems_` 把自己的数组释放了。
2. `other` 就是自己，`other.elems_` 现在已经悬空。
3. 从悬空指针复制 → 未定义行为。

### ② 为什么必须先 `delete[]`

旧数组的地址马上要被覆盖。不先释放，就永远找不到了 → 内存泄漏。

### ③ 为什么不能用初始化列表

初始化列表只在构造对象时用。赋值时对象早就构造完了。

### ④ 为什么要复制 `logical_` 和 `allocated_`

不只是复制数据，大小也要同步。

### ⑤ 复制内容

只复制 `logical_` 个有效元素。

### ⑥ 为什么返回 `*this`

支持链式：

```cpp
a = b = c;
cout << (a = b);
```

`this` 是指针，`*this` 才是对象本身。

### 一个更安全的顺序（了解）

上面是“先删后建”。如果 `new` 失败，对象会留下悬空指针。

更稳的写法是“先建后删”：

```cpp
std::string* newElems = new std::string[other.allocated_];
std::copy(other.elems_, other.elems_ + other.logical_, newElems);
delete[] elems_;
elems_ = newElems;
logical_ = other.logical_;
allocated_ = other.allocated_;
return *this;
```

[⬆ 返回目录](#toc)

---

<a id="s12"></a>

## 12. Rule of Three / Five / Zero

### Rule of Three

> 析构、拷贝构造、拷贝赋值，**只要写了一个，另外两个基本也得写。**

因为它们都在处理同一份资源：

| 函数 | 和资源的关系 |
|---|---|
| 析构 | 释放资源 |
| 拷贝构造 | 复制资源 |
| 拷贝赋值 | 先释放旧的，再复制 |

如果你需要自己写析构（说明你拥有资源），拷贝时也一定需要特殊处理。

### Rule of Five

C++11 加了移动构造、移动赋值，合称五个。

### Rule of Zero

> 类里不直接管资源 → 一个都不用写。

```cpp
class Student {
    std::string name_;
    std::vector<std::string> hobbies_;
};
```

`std::string` 和 `std::vector` 自己管理内存，默认拷贝和析构完全正确。

A3 就属于 Rule of Zero。

[⬆ 返回目录](#toc)

---

<a id="s13"></a>

## 13. `= default` 与 `= delete`

### `= default`：把默认版要回来

你写了带参构造后，默认构造不再生成：

```cpp
class Point {
public:
    Point(int x, int y) : x_(x), y_(y) {}
private:
    int x_, y_;
};

Point p;   // ❌ 没有默认构造函数
```

解决：

```cpp
class Point {
public:
    Point() = default;                        // 让编译器生成默认构造
    Point(int x, int y) : x_(x), y_(y) {}
private:
    int x_, y_;
};
```

和写 `Point() {}` 的区别：

```cpp
Point() {}          // 你自己写了一个空函数体
Point() = default;  // 让编译器生成它本来会生成的那个
```

大多数时候效果一样，但 `= default` 表达的是“我要编译器原版”。

### `= delete`：明确禁止

如果什么都不写，编译器会自动生成拷贝构造：

```cpp
class NonCopyable {
    int x_;
};

NonCopyable a;
NonCopyable b = a;   // ✅ 能拷贝
```

“不写”不等于“禁止”。要禁止：

```cpp
class NonCopyable {
public:
    NonCopyable() = default;
    NonCopyable(const NonCopyable&) = delete;
    NonCopyable& operator=(const NonCopyable&) = delete;
};
```

```cpp
NonCopyable a;
NonCopyable b = a;   // ❌ use of deleted function
```

> 原笔记里的 `NonCoyable` 是笔误，应为 `NonCopyable`。

### `= delete` 的本质

函数**还存在**，只是被标记为“删除”。

- 编译器看得到它 → 知道你想禁止。
- 一旦调用 → 直接报错。

### 为什么 `std::ifstream` 禁止拷贝

一个文件流代表“一个打开的文件”。

如果允许拷贝：

- 两个对象都以为自己拥有这个文件。
- 一个先析构，关闭文件。
- 另一个再用 → 文件已经关了。

所以标准库直接：

```cpp
ifstream(const ifstream&) = delete;
```

### `= delete` 也能用在普通函数上

```cpp
void f(int);
void f(double) = delete;

f(3);      // ✅ 调用 f(int)
f(3.14);   // ❌ 调用被删除的 f(double)
```

用途：禁止某些隐式转换。

### 两条规则

| 规则 | 说明 |
|---|---|
| `= default` 只能用于特殊成员函数 | 默认构造、拷贝/移动构造、拷贝/移动赋值、析构 |
| `= delete` 可以用于任何函数 | 成员函数、普通函数都行 |
| 两者都写在声明处 | 不能写函数体，也不能在类外补 |
| `= default` 是“允许并生成” | `= delete` 是“禁止使用” |

### 一句话对比

```cpp
Point() = default;                    // 我要默认构造
Point(const Point&) = delete;         // 我不要拷贝
```

> `= default`：给我。
> `= delete`：别给，谁用谁报错。

[⬆ 返回目录](#toc)

---

<a id="s14"></a>

## 14. private 函数的作用

### 是什么

> **private 函数 = 类内部的工具函数，只给类里其他成员函数用。**

```cpp
class Student {
public:
    void setGrade(double grade) {
        if (isValidGrade(grade)) {   // 类内调用
            grade_ = grade;
        }
    }

private:
    bool isValidGrade(double grade) const {
        return grade >= 0.0 && grade <= 100.0;
    }

    double grade_;
};
```

> 原笔记写“智能给类里其他成员函数用”，应为“只能给”。

### 为什么需要

不抽函数，检查逻辑要写两遍。规则一改，两处都得动。

抽出来后：

- 规则只写一次。
- 外部不需要知道判断细节。
- 外部不能绕过检查。

### 谁能调用

| 调用者 | 能否调用 |
|---|---|
| 同一个类的成员函数 | ✅ |
| 类外（`main`） | ❌ |
| friend | ✅ |

```cpp
Student s;
s.setGrade(90);       // ✅
s.isValidGrade(90);   // ❌ private
```

### 类内调用不用写对象名

```cpp
isValidGrade(grade);        // 等价于 this->isValidGrade(grade)
```

因为 private 函数也是成员函数，自带 `this`。

### 比喻

- `public` = 餐厅菜单，顾客能点。
- `private` = 后厨流程，顾客不能进。
- `setGrade` 是“点菜”，`isValidGrade` 是后厨检查食材的步骤。

[⬆ 返回目录](#toc)

---

<a id="s15"></a>

## 15. 四个函数的自动生成条件

### 总表

| 函数 | 什么时候自动生成 | 默认行为 |
|---|---|---|
| 默认构造 | 你**一个构造函数都没写** | 成员默认初始化（`int` 不保证是 0） |
| 拷贝构造 | 你没写拷贝构造 | 逐成员复制（指针只复制地址） |
| 拷贝赋值 | 你没写拷贝赋值 | 逐成员复制（指针只复制地址） |
| 析构 | 你没写析构 | 什么都不做（不释放指针） |

### “浅拷贝函数”不是一个单独的函数

准确说法：

> 编译器生成的拷贝构造和拷贝赋值，**行为是浅拷贝**。

```cpp
class Point {
    int x_, y_;
};

Point a{1, 2};
Point b = a;   // 编译器生成的拷贝构造
```

做的事：

```cpp
b.x_ = a.x_;
b.y_ = a.y_;
```

### 三种“不生成”或“生成成删除”的情况

**① 默认构造：你写了任何构造函数，它就不生成**

```cpp
class Fraction {
public:
    Fraction(int n, int d);
};
Fraction f;   // ❌ 没有默认构造
```

但拷贝构造、拷贝赋值、析构仍然自动生成。

**② 成员不可拷贝 → 拷贝构造被删除**

```cpp
class Logger {
    std::ifstream file_;   // ifstream 禁止拷贝
};
```

编译器生成的拷贝构造会是：

```cpp
Logger(const Logger&) = delete;
```

**③ 你写了移动构造 / 移动赋值 → 拷贝被删除**

这是 L13 的内容，先记结论：

```cpp
class T {
    T(T&&) noexcept;   // 写了移动构造
};
```

那么拷贝构造和拷贝赋值会被删除，除非你显式 `= default`。

### 三个例子

**例子 1：`Point`（只有 int）**

四个全部自动生成，完全正确，不用写。

**例子 2：`Fraction`（只有带参构造）**

| 函数 | 有没有 |
|---|---|
| 默认构造 | ❌ 没有 |
| 拷贝构造 | ✅ 有（浅拷贝） |
| 拷贝赋值 | ✅ 有（浅拷贝） |
| 析构 | ✅ 有（什么都不做） |

需要 `Fraction f;` 就补：

```cpp
Fraction() = default;
```

**例子 3：`StringVector`（有裸指针）**

| 函数 | 自动生成的版本 | 问题 |
|---|---|---|
| 拷贝构造 | 只复制指针 | 两个对象共用一块 → double free |
| 拷贝赋值 | 只复制指针 | 同上，还泄漏旧数组 |
| 析构 | 什么都不做 | 数组永远不释放 → 泄漏 |

必须三个全手写（Rule of Three）。

### 总结表

| 你的类长什么样 | 要写什么 |
|---|---|
| 只有 `int` / `double` / `std::string` / `std::vector` | 什么都不用写（Rule of Zero） |
| 有裸指针 + `new[]` | 析构、拷贝构造、拷贝赋值都写（Rule of Three） |
| 想禁止拷贝 | 拷贝构造、拷贝赋值 `= delete` |
| 写了带参构造，还想要默认构造 | `T() = default;` |

[⬆ 返回目录](#toc)

---

<a id="s16"></a>

## 16. 完整可运行例子：StringVector

```cpp
#include <algorithm>
#include <iostream>
#include <string>

class StringVector {
public:
    StringVector() : elems_(nullptr), logical_(0), allocated_(0) {}

    StringVector(std::initializer_list<std::string> init)
        : elems_(new std::string[init.size()]),
          logical_(init.size()),
          allocated_(init.size()) {
        std::copy(init.begin(), init.end(), elems_);
    }

    StringVector(const StringVector& other)
        : elems_(new std::string[other.allocated_]),
          logical_(other.logical_),
          allocated_(other.allocated_) {
        std::copy(other.elems_, other.elems_ + other.logical_, elems_);
    }

    StringVector& operator=(const StringVector& other) {
        if (this == &other) return *this;

        delete[] elems_;
        elems_ = new std::string[other.allocated_];
        logical_ = other.logical_;
        allocated_ = other.allocated_;
        std::copy(other.elems_, other.elems_ + other.logical_, elems_);

        return *this;
    }

    ~StringVector() {
        delete[] elems_;
    }

    std::size_t size() const {
        return logical_;
    }

    const std::string& operator[](std::size_t i) const {
        return elems_[i];
    }

private:
    std::string* elems_;
    std::size_t logical_;
    std::size_t allocated_;
};

int main() {
    StringVector a{"x", "y", "z"};
    StringVector b = a;    // 拷贝构造
    StringVector c;        // 默认构造
    c = a;                 // 拷贝赋值
    c = c;                 // 自赋值

    std::cout << a[0] << b[1] << c[2] << "\n";   // xyz
}
```

[⬆ 返回目录](#toc)

---

<a id="s17"></a>

## 17. 拷贝省略（RVO）

编译器有时会跳过拷贝 / 移动，直接在目标位置构造对象。C++17 起有些情况是强制的。

```cpp
#include <iostream>

struct Demo {
    Demo()                { std::cout << "构造\n"; }
    Demo(const Demo&)     { std::cout << "拷贝\n"; }
    Demo(Demo&&) noexcept { std::cout << "移动\n"; }
    ~Demo()               { std::cout << "析构\n"; }
};

Demo make() {
    Demo local;
    return local;
}

int main() {
    std::cout << "--- A ---\n";
    Demo a = Demo();   // C++17 强制省略

    std::cout << "--- B ---\n";
    Demo b = make();   // NRVO，可能省略

    std::cout << "--- C ---\n";
    Demo c = b;        // 真正的拷贝
}
```

通常输出：

```text
--- A ---
构造
--- B ---
构造
--- C ---
拷贝
```

### 三种情况

| 写法 | 说明 |
|---|---|
| `Demo a = Demo();` | C++17 强制省略，直接构造 `a` |
| `return local;` | NRVO：允许省略，大多数编译器会做 |
| `Demo c = b;` | 真正的拷贝 |

### 省略不了的情况

| 写法 | 能否省略 |
|---|---|
| `return local;`（局部变量） | ✅ 通常可以 |
| `return Demo();`（临时对象） | ✅ C++17 强制 |
| `return member_;`（返回成员） | ❌ 会拷贝 |
| `return param_;`（返回参数） | ❌ 不能 NRVO，可能移动 |
| `return cond ? a : b;` | ❌ 通常不能 |

### 实用结论

```cpp
Demo make() {
    Demo local;
    return local;            // ✅ 可能 NRVO
}
```

不要写：

```cpp
return std::move(local);     // ❌ 阻止 NRVO
```

能省略时，省略比移动更快。省略没发生时，有移动构造就移动，否则拷贝（L13）。

[⬆ 返回目录](#toc)

---

<a id="s18"></a>

## 18. 易错清单

1. 拷贝构造参数按值传 → 无限递归。
2. 拷贝构造忘了 `new` → 两个对象共用一块。
3. 拷贝赋值忘了 `delete[]` → 内存泄漏。
4. 拷贝赋值忘了自赋值检查 → `v = v` 崩。
5. 拷贝赋值忘了 `return *this` → 链式调用出错。
6. `delete` 和 `delete[]` 混用。
7. 以为默认析构会释放指针 → 泄漏。
8. 给会 `new` 的拷贝构造加 `noexcept` → 异常直接 terminate。
9. 成员初始化顺序和声明顺序不一致 → 看似随机的问题。
10. 该用 Rule of Zero 却手写一堆 → 容易写错。
11. `= delete` 不是“函数不存在”，是“存在但禁止调用”。
12. `T b = a;` 是拷贝构造，不是赋值。
13. 写了带参构造后忘了补默认构造。
14. 成员里放 `ifstream` 等不可拷贝类型 → 默认拷贝被删除。

[⬆ 返回目录](#toc)

---

<a id="s19"></a>

## 19. 自测题

**1. `Point a{1,2}; Point b = a;` 调用哪个函数？**

拷贝构造。

**2. 默认构造什么时候会自动生成？**

一个构造函数都没写的时候。

**3. `T b = a;` 是拷贝构造还是拷贝赋值？**

拷贝构造，因为 `b` 刚出生。

**4. 默认拷贝对 `std::string*` 成员有什么问题？**

只复制指针，两个对象共用一块内存。

**5. 写出双对象共享数组的三个后果。**

改一个另一个也变；一方销毁另一方悬空；两个都销毁 double free。

**6. 拷贝构造参数为什么必须是 `const T&`？**

按值传会调用拷贝构造自身，无限递归。

**7. 拷贝赋值第一步为什么要检查 `this == &other`？**

防止自赋值先 `delete[]` 自己的数据，再从悬空指针复制。

**8. Rule of Three 指哪三个函数？**

析构、拷贝构造、拷贝赋值。

**9. `= delete` 的函数是“不存在”还是“存在但禁止调用”？**

存在但禁止调用，调用即编译错误。

**10. 只有 `std::string` 和 `std::vector` 成员的类，需要手写析构吗？**

不需要。Rule of Zero，标准容器自己管理资源。

[⬆ 返回目录](#toc)

---

<a id="s20"></a>

## 20. 一句话总结

> **默认拷贝复制“值”，指针成员复制的是“地址”。**
> 类拥有资源时，必须自己写析构、拷贝构造、拷贝赋值（Rule of Three）；
> 类不直接管资源时，一个都别写（Rule of Zero）。

[⬆ 返回目录](#toc)
