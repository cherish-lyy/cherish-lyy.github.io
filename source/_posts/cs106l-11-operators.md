---
title: CS106L 11 · 运算符重载（Operators）
date: 2026-12-08 22:00:00
tags: [CS106L, C++]
categories: [CS 自学, CS106L]
---

这是 CS106L 运算符重载部分的完整笔记（整理版）：常见运算符的重载方式、成员与非成员的取舍、返回类型与 const 的选择。

<!-- more -->


> **一句话主线：运算符重载 = 给符号写函数。函数写在哪，决定谁被贴在左边。**
>
> 这一讲所有“为什么”，都从这条线推出来。

<a id="toc"></a>

## 目录

| # | 小节 |
|---|---|
| 1 | [操作数：左与右](#s1) |
| 2 | [翻译：`a + b` 其实是函数调用](#s2) |
| 3 | [成员函数吃掉左操作数](#s3) |
| 4 | [`cout << f` 为什么不能写成成员](#s4) |
| 5 | [`std::` 命名空间](#s5) |
| 6 | [三种写法：成员 / 全局 / friend](#s6) |
| 7 | [friend：全局函数的 private 通行证](#s7) |
| 8 | [`#pragma once` 与 `inline`](#s8) |
| 9 | [返回值 vs 返回引用](#s9) |
| 10 | [const、explicit、配套规则、二义性](#s10) |
| 11 | [完整代码与逐行说明](#s11) |
| 12 | [易错清单](#s12) |
| 13 | [自测题与答案](#s13) |
| 14 | [知识树总结](#s14) |
| 15 | [Q&A：笔记里的疑问](#s15) |

---

<a id="s1"></a>

## 1. 操作数：左与右

### 是什么

```text
3 + 5 = 8
```

- `+` 是**运算符**（操作符），表示“要做一个动作”。
- `3` 和 `5` 是**操作数**，表示“动作作用在谁身上”。

> **操作数 = 被操作的东西。**

### 左操作数 / 右操作数

```text
   3  +  5
   ↑     ↑
 左边    右边
```

- 站在运算符左边的 → **左操作数**
- 站在运算符右边的 → **右操作数**

只看位置，不看身份。

### 代码里一样看

| 写法 | 运算符 | 左操作数 | 右操作数 |
|---|---|---|---|
| `x = 5` | `=` | `x` | `5` |
| `cout << f` | `<<` | `cout` | `f` |
| `v[0]` | `[]` | `v` | `0` |

### 一元 / 二元

```cpp
-x
!flag
++i
```

只有一个操作数 → **一元运算符**。

`+ - * / <<` 有两个 → **二元运算符**。

“一元/二元”指数量的个数。

### 为什么必须分左右

因为很多动作左右不对称：

```text
10 - 3 = 7
3 - 10 = -7      ← 结果不同

cout << f        ← 把 f 送进屏幕
f << cout        ← 把屏幕送进 f？没有意义
```

位置不同，意思不同。

[⬆ 返回目录](#toc)

---

<a id="s2"></a>

## 2. 翻译：`a + b` 其实是函数调用

### 先复习：函数调用

```cpp
add(3, 5);
```

- `add` 是函数名。
- `3, 5` 是参数。
- 意思：执行 `add`，把 `3` 和 `5` 交给它。

### C++ 的规则

> 对你自己的类，`a + b` 不是魔法，它就是一次函数调用。

编译器看到 `a + b`：

1. 找一个名字叫 `operator+` 的函数。
2. 把 `a`、`b` 交给它。
3. 执行。

```cpp
a + b;                // 你写的（快捷键）
operator+(a, b);      // 实际执行的（完整命令）
```

**“翻译” = 编译器把符号写法改写成函数调用写法。**

### 为什么必须翻译

`int` 的 `+` 是编译器内置的，天生会算。

但你写的 `Fraction`，编译器不知道 `+` 是什么意思，只能去找用户写的 `operator+`。

### 名字必须叫 `operator+`

编译器内部有一张固定的表：

| 你写的符号 | 它去找的函数名 |
|---|---|
| `a + b` | `operator+` |
| `a - b` | `operator-` |
| `a * b` | `operator*` |
| `cout << f` | `operator<<` |

它不认识英文，只做名字匹配。

```cpp
Fraction add(Fraction a, Fraction b);   // ✅ 能调用 add(a, b)
f1 + f2;                                // ❌ 报错：no match for 'operator+'
```

报错里写的是 `operator+`，不是 `add`，因为编译器根本没看 `add`。

### 为什么不能直接把函数命名成 `+`

C++ 规定名字只能由字母、数字、下划线组成，不能是 `+`。

```cpp
Fraction +(Fraction, Fraction);   // ❌ 语法错误
```

所以语言规定用拼写：`operator` + 符号 → `operator+`。

### 你可以完全不用 `+`

```cpp
Fraction add(Fraction a, Fraction b);
add(f1, f2);     // ✅ 够用
```

只是 `f1 + f2` 永远不会工作。

> 想要 `+` 这个写法 → 函数必须叫 `operator+`。

### 两种放法

```cpp
// 全局函数
int add(int x, int y);
add(3, 5);           // 2 个参数
```

```cpp
// 成员函数
struct Calc {
    int add(int y) { return 0 + y; }
};
Calc c;
c.add(5);            // 1 个参数 + 点号左边的 c
```

| 放哪 | 怎么调用 | 括号里几个 |
|---|---|---|
| 全局 | `add(3, 5)` | 2 |
| 类里 | `c.add(5)` | 1（另一个是 `c`） |

[⬆ 返回目录](#toc)

---

<a id="s3"></a>

## 3. 成员函数吃掉左操作数

### 先看一个能算的例子

```cpp
struct Calc {
    int value;
    int add(int y) {
        return value + y;
    }
};

Calc c{10};
c.add(5);      // 15
```

`add` 的括号里只有一个参数 `5`，另一个数从哪来？

**是 `c` 自己。** 函数里的 `value` 自动是 `c.value`。

> 成员函数不传“自己”，因为它长在“自己”身上。

### 所以成员函数参数少一个

| 写法 | 参数表写几个 | 另一个从哪来 |
|---|---|---|
| 全局 `add(a, b)` | 2 | 两个都写 |
| 成员 `c.add(b)` | 1 | 点号左边的 `c` |

C++ 把点号左边那个对象，在函数内部叫 **`this`**。

> `this` = “我自己” = 点号左边那个对象。

### 套到 `operator+` 上

```cpp
class Fraction {
public:
    Fraction operator+(const Fraction& rhs) const {
        // num_      = 我自己的分子
        // den_      = 我自己的分母
        // rhs.num_  = 右边那个对象的分子
        // rhs.den_  = 右边那个对象的分母
    }
private:
    int num_, den_;
};
```

调用 `f1 + f2` 时：

```cpp
f1.operator+(f2);
```

- `this` 指向 `f1`，所以 `num_` 就是 `f1.num_`。
- `rhs` 绑定 `f2`，所以 `rhs.num_` 就是 `f2.num_`。

举例：`f1 = 1/2`，`f2 = 1/3`：

| 写法 | 值 |
|---|---|
| `num_` | 1 |
| `den_` | 2 |
| `rhs.num_` | 1 |
| `rhs.den_` | 3 |

### 两个后果

**后果一：左操作数必须是本类对象**

```cpp
f1 + f2;     // ✅
2 + f1;      // ❌ 翻译成 2.operator+(f1)，int 没这个函数
```

**后果二：点号左边自动成为第一个操作数**

这不是优化，是成员函数的工作原理。

[⬆ 返回目录](#toc)

---

<a id="s4"></a>

## 4. `cout << f` 为什么不能写成成员

### 先看这一句

```cpp
cout << f;
```

- 左操作数：`cout`
- 右操作数：`f`

### 如果写成 `Fraction` 的成员

成员的规则：点号左边必须是本类对象。

所以能触发它的写法只能是：

```cpp
f.operator<<(cout);
```

也就是：

```cpp
f << cout;
```

方向反了。

**编译器看到 `cout << f` 时，只会去 `ostream` 里找成员，不会看 `Fraction` 的成员。**

### 写成 `ostream` 的成员行不行

理论上：

```cpp
cout.operator<<(f);
```

标准库确实有这些成员：

```cpp
ostream::operator<<(int)
ostream::operator<<(double)
ostream::operator<<(const char*)
ostream::operator<<(const std::string&)
```

但**没有** `operator<<(Fraction)`，因为标准库写的时候还没有你的类。

而且 C++ **不允许给已经定义好的类追加成员函数**：

```cpp
// ❌ 不存在这种写法
void std::ostream::operator<<(const Fraction& f) { ... }
```

### 唯一出路：全局函数

```cpp
std::ostream& operator<<(std::ostream& os, const Fraction& f);
```

```cpp
cout << f;
// 翻译成
operator<<(cout, f);
```

全局函数没有“归属类”，两个操作数都当参数传进去。

### 但全局函数进不了 private

```cpp
class Fraction {
    friend std::ostream& operator<<(std::ostream& os, const Fraction& f);
};
```

friend 只做一件事：让这个全局函数能读 private。

[⬆ 返回目录](#toc)

---

<a id="s5"></a>

## 5. `std::` 命名空间

### 解决什么问题

两个人都写 `print`，名字撞车。

### 加“姓”

```cpp
namespace alice {
    int add(int a, int b) { return a + b; }
}

namespace bob {
    int add(int a, int b) { return a * b; }
}
```

```cpp
alice::add(2, 3);   // 5
bob::add(2, 3);     // 6
```

`::` 读作“的”。

### `std` 是标准库的姓

```cpp
std::cout
std::string
std::vector
std::sort
std::ostream
```

`std::cout` = std 家的 `cout`。

- `std::cout` 是一个**对象**。
- 它的类型是 `std::ostream`。
- `ostream::cout` ❌ 不存在，因为 `cout` 不是 ostream 的成员。

### 为什么有时不写 `std::`

```cpp
using namespace std;
```

意思：以后名字不带姓，默认都去 `std` 找。

也可以只放行一个：

```cpp
using std::cout;
```

不写 `using` 又不带 `std::`：

```cpp
cout << 3;    // ❌ 'cout' was not declared
```

### `::` 的两种左边

| 左边 | 例子 | 意思 |
|---|---|---|
| 命名空间 | `std::cout` | std 里的 cout |
| 类 | `Fraction::operator+` | Fraction 类里的成员 |

### 头文件里不要写 `using namespace std;`

它会传染给所有包含这个头文件的 `.cpp`，容易和 `count`、`size`、`distance` 撞名。

[⬆ 返回目录](#toc)

---

<a id="s6"></a>

## 6. 三种写法：成员 / 全局 / friend

### 先纠正两个术语

| 术语 | 意思 | 例子 |
|---|---|---|
| **函数重载** | 同一个函数名，参数不同 | `print(int)`、`print(double)` |
| **运算符重载** | 给符号写一个函数 | `operator+` |

这一讲讲的是**运算符重载**。

### 写法 A：全局函数

```cpp
Fraction operator+(Fraction a, Fraction b);
```

翻译：`operator+(f1, f2)`，两个参数。

### 写法 B：成员函数

```cpp
class Fraction {
public:
    Fraction operator+(const Fraction& b) const;
};
```

翻译：`f1.operator+(f2)`，一个参数 + 点号左边的 `f1`。

### 写法 C：全局函数 + friend

```cpp
class Fraction {
    friend Fraction operator+(Fraction a, Fraction b);   // 类内声明
};

Fraction operator+(Fraction a, Fraction b) { ... }       // 类外定义
```

翻译：和写法 A 一样，`operator+(f1, f2)`。

friend 不改变调用方式，只改变“能不能进 private”。

### 三种写法对照

| | 全局 | 成员 | 全局 + friend |
|---|---|---|---|
| 是成员吗 | ❌ | ✅ | ❌ |
| `f1 + f2` 翻译成 | `operator+(f1, f2)` | `f1.operator+(f2)` | `operator+(f1, f2)` |
| 参数表写几个 | 2 | 1 | 2 |
| 左操作数必须是本类吗 | ❌ | ✅ | ❌ |
| 能访问 private | ❌ | ✅ | ✅ |
| 有没有 `this` | 无 | 有 | 无 |
| 类外定义怎么写 | 直接写 | `Fraction::operator+` | 直接写，不加 friend |

[⬆ 返回目录](#toc)

---

<a id="s7"></a>

## 7. friend：全局函数的 private 通行证

### 它解决什么问题

```cpp
Fraction operator+(Fraction a, Fraction b) {
    return Fraction(a.num_ + b.num_, a.den_);   // ❌ private
}
```

报错：

```text
error: 'int Fraction::num_' is private within this context
```

三条路：

| 办法 | 评价 |
|---|---|
| 加 getter | 安全，但啰嗦 |
| 加 friend | 直接、常用 |
| 字段改 public | 不推荐，封装没了 |

```cpp
class Fraction {
    friend Fraction operator+(Fraction a, Fraction b);
private:
    int num_, den_;
};
```

翻译：这个全局函数是我朋友，允许它进 private。

### 写法规则

| 规则 | 说明 |
|---|---|
| 声明写在类内 | `friend 返回类型 函数名(参数);` |
| 定义写在类外 | 不写 `friend`，不写 `Fraction::` |
| 也可以直接在类内定义 | 此时隐式 `inline` |
| 写在 public / private 区都一样 | friend 不受访问区影响 |

```cpp
// 类内声明
class Fraction {
    friend std::ostream& operator<<(std::ostream&, const Fraction&);
};

// 类外定义：什么都不加
std::ostream& operator<<(std::ostream& os, const Fraction& f) {
    os << f.num_ << "/" << f.den_;
    return os;
}
```

### 五条性质

| 性质 | 意思 |
|---|---|
| 不是成员 | 没有 `this`，调用不用对象 |
| 单向 | 我让你进我家，不代表你能进我家 |
| 不传递 | 你朋友的朋友，不是你朋友 |
| 不继承 | 爸爸的朋友不是儿子的朋友 |
| 只是权限 | 不改变调用方式，只改变能不能碰 private |

**“不是成员”的验证：**

```cpp
class Fraction {
    friend std::ostream& operator<<(std::ostream& os, const Fraction& f) {
        os << num_;       // ❌ num_ 是谁的？
        os << f.num_;     // ✅ 必须点名
        return os;
    }
private:
    int num_;
};
```

```cpp
operator<<(cout, f);    // ✅ 直接叫名字
f.operator<<(cout);     // ❌ 不是成员
```

### 什么时候用哪种（先分强制/推荐）

**语言强制必须成员：** `=` `[]` `()` `->`

| 运算符 | 为什么必须贴对象 |
|---|---|
| `=` | `a = b` 要修改 a 自己 |
| `[]` | `a[i] = 5` 要修改 a 内部 |
| `()` | `a(1, 2)` 让对象像函数 |
| `->` | `p->x` 让对象像指针 |

**语言强制必须全局：** `<<` `>>`（左操作数是流）

**习惯推荐成员（不是强制）：** `+=` `-=` `*= ` `++` `--`（改自己）

**自由选择：** `+ - * / == <`

- 想支持 `2 + f` 这种对称写法 → 全局 + friend
- 只要求 `f + 2` → 成员，加 `const`

**需要 private 的全局函数** → 加 friend

### 决策流程

```text
第 1 问：是 = [] () -> 吗？
         是 → 必须成员

第 2 问：是 << >> 吗？
         是 → 必须全局

第 3 问：会修改左边那个对象吗？
         会（+= ++ --） → 成员，返回引用
         不会（+ == <）
              → 要 2 + f → 全局 + friend
              → 只要 f + 2 → 成员，const
```

[⬆ 返回目录](#toc)

---

<a id="s8"></a>

## 8. `#pragma once` 与 `inline`

### `#pragma once` 管什么

同一个 `.cpp` 里，同一个头文件被包含两次。

```cpp
#include "a.h"
#include "a.h"     // 第二次被跳过
```

### 它管不了什么

```cpp
// a.h
#pragma once

void hello() { std::cout << "hi\n"; }
```

```cpp
// main.cpp
#include "a.h"      // 一份 hello

// other.cpp
#include "a.h"      // 又一份 hello
```

两个 `.cpp` 分开编译，各自拿到一份定义。链接时：

```text
multiple definition of `hello()'
```

### 分工表

| 问题 | 谁解决 |
|---|---|
| 同一个 `.cpp` 内重复包含 | `#pragma once` |
| 不同 `.cpp` 之间重复定义 | `inline` |

> `#pragma once` 是“同一间教室不重复发书”。
> `inline` 是“允许多间教室各有一本，最后合并成一本”。

### 隐式 inline

```cpp
class Fraction {
public:
    int getNum() const { return num_; }   // 直接写在类里
};
```

这个头文件被多个 `.cpp` 包含，每个都有一份 `getNum`。

语言规定：

> **直接写在类定义里面的函数，自动是 `inline`。**

所以不会重复定义。friend 写在类里带函数体，同理。

[⬆ 返回目录](#toc)

---

<a id="s9"></a>

## 9. 返回值 vs 返回引用

### 两种“给出去”的方式

| 方式 | 做什么 | 比喻 |
|---|---|---|
| 返回值 `Fraction` | 复制一份 | 打包一份菜给你 |
| 返回引用 `Fraction&` | 告诉原件在哪 | 告诉你菜还在锅里 |

判断只有一个问题：

> **函数结束时，这个东西还活着吗？**

- 活着 → 可以返回引用
- 死了 → 必须返回值

### 局部变量不能返回引用

```cpp
int good() {
    int x = 5;
    return x;       // ✅ 复制出去
}

int& bad() {
    int x = 5;
    return x;       // ❌ x 马上销毁
}
```

`bad()` 返回悬空引用，使用就是未定义行为。

### `operator+` 为什么返回值

```cpp
Fraction operator+(const Fraction& a, const Fraction& b) {
    Fraction result(...);   // 函数内新建
    return result;          // ✅ 复制出去
}
```

`result` 是局部变量，函数结束就销毁。

### `operator+=` 为什么返回引用

```cpp
Fraction& operator+=(const Fraction& rhs) {
    ...
    return *this;           // ✅ 返回调用者自己
}
```

```cpp
Fraction a(1, 2);
a += b;    // 改的是 a，a 在函数外活着
```

| 写法 | 是什么 |
|---|---|
| `this` | 指向调用者的指针 |
| `*this` | 调用者对象本身 |

返回类型是 `Fraction&`，所以 `return *this;`，不是 `return this;`。

### 为什么 `+=` 不返回 void

```cpp
a += b += c;        // 需要 b += c 返回 b
cout << (a += b);   // 需要返回值可打印
```

### 总结表

| 函数 | 结果 | 结束后活着吗 | 返回 |
|---|---|---|---|
| `operator+=` | 调用者自己 | ✅ | 引用 |
| `operator+` | 函数内新建 | ❌ | 值 |
| `operator<<` | 传进来的流 | ✅ | 引用 |
| `operator==` | `bool` 临时值 | ❌ | 值 |

> **结果是自己或外面传进来的 → 引用。**
> **结果是函数里新造的 → 值。**

[⬆ 返回目录](#toc)

---

<a id="s10"></a>

## 10. const、explicit、配套规则、二义性

### const 的三个位置

**① 参数**

```cpp
Fraction operator+(const Fraction& a, const Fraction& b);
```

不复制，也不许改参数。

**② 成员函数末尾**

```cpp
Fraction operator+(const Fraction& rhs) const;
```

承诺不改成员变量。

```cpp
const Fraction f(1, 2);
f.getNum();     // ✅ getNum 是 const
f += g;         // ❌ += 会改成员
```

> const 对象只能调用 const 成员函数。

| 函数 | 加 const |
|---|---|
| `operator+`、`operator==`、getter | ✅ |
| `operator+=`、setter | ❌ |
| `operator<<` 的第二个参数 | ✅ `const Fraction&` |

**③ 返回值**（了解即可）

```cpp
const Fraction& getRef() const;
```

### `explicit` 是什么

构造函数默认允许**隐式转换**：

```cpp
Fraction(int n = 0, int d = 1);            // 允许 int → Fraction
```

所以 `2 + f` 才能成立：`2` 自动变成 `Fraction(2)`。

如果加 `explicit`：

```cpp
explicit Fraction(int n = 0, int d = 1);   // 禁止隐式转换
```

那么：

```cpp
Fraction f = 2;     // ❌
2 + f;              // ❌ 2 不能自动转成 Fraction
Fraction f(2);      // ✅ 显式构造可以
```

**要不要加 explicit：**

- 希望 `2` 能当 Fraction 用 → 不加
- 怕别人不小心传错类型 → 加

### 配套规则

| 有 | 就配 | 否则 |
|---|---|---|
| `+` | `+=` | 能 `a + b` 不能 `a += b`，很怪 |
| `==` | `!=` | C++20 起 `!=` 可由 `==` 推导 |
| `<` | `> <= >=` | 看需要 |

**不要重载 `,`、`&&`、`||`。**

- `&&` / `||` 重载后会失去短路求值。
- 逗号运算符几乎没人能看懂。

> 这两条现在**知道即可**，不用专门练。以后遇到再回来看。

### 二义性

```cpp
class Fraction {
public:
    Fraction operator+(const Fraction& rhs) const;   // 成员版
};

Fraction operator+(const Fraction& a, const Fraction& b);   // 全局版
```

```cpp
f1 + f2;   // ❌ ambiguous overload for 'operator+'
```

**同一个运算符，成员和全局只能留一个。**

[⬆ 返回目录](#toc)

---

<a id="s11"></a>

## 11. 完整代码与逐行说明

```cpp
#include <iostream>

class Fraction {
public:
    Fraction(int n = 0, int d = 1) : num_(n), den_(d) {}
    // 没有 explicit，所以 2 能隐式变成 Fraction

    // ① 成员：改自己，返回引用
    Fraction& operator+=(const Fraction& rhs) {
        num_ = num_ * rhs.den_ + rhs.num_ * den_;
        den_ *= rhs.den_;
        return *this;
    }

    // ② 全局：需要读 private，加 friend
    friend bool operator==(const Fraction& a, const Fraction& b);

    // ③ 全局：需要读 private，加 friend
    friend std::ostream& operator<<(std::ostream& os, const Fraction& f);

private:
    int num_, den_;
};

// 全局 operator+：按值收左操作数，复用 +=
// 这里没有加 friend，因为它只用公开的 +=，没有直接碰 num_ / den_。
Fraction operator+(Fraction lhs, const Fraction& rhs) {
    lhs += rhs;
    return lhs;
}

bool operator==(const Fraction& a, const Fraction& b) {
    return a.num_ * b.den_ == b.num_ * a.den_;
}

std::ostream& operator<<(std::ostream& os, const Fraction& f) {
    os << f.num_ << "/" << f.den_;
    return os;
}

int main() {
    Fraction a(1, 2), b(1, 3);

    std::cout << a << " + " << b << " = " << (a + b) << "\n";
    std::cout << "2 + a = " << (2 + a) << "\n";   // 隐式转换
    std::cout << "a == b ? " << (a == b) << "\n";
}
```

### 逐行对应

| 代码 | 对应规则 |
|---|---|
| `Fraction(int n = 0, int d = 1)` | 让 `2 + a` 成立（隐式转换） |
| `operator+=` 成员、返回 `*this` | 成员贴左操作数；改自己返回引用 |
| `operator+` 全局、返回值 | 造新对象；支持左右对称 |
| `operator+` 不加 friend | friend 只在需要 private 时加 |
| `operator==` / `<<` 加 friend | 函数体直接读 `num_` |
| `<<` 返回 `os` | 支持链式输出；谁传进来返回谁 |
| `const Fraction&` | 不复制、不改 |

[⬆ 返回目录](#toc)

---

<a id="s12"></a>

## 12. 易错清单

1. 把 `operator<<` 写成 `Fraction` 的成员 → 能用的语法变成 `f << cout`。
2. `const` 对象调用非 const 成员函数 → 编译错误。
3. 成员函数参数表写 2 个（忘了左操作数是 `this`）。
4. `operator+` 返回 `Fraction&` → 返回局部变量，悬空。
5. `operator+=` 忘了 `return *this;` → 链式调用拿到垃圾。
6. `friend` 写在类外 → 语法错误。
7. friend 函数定义时加了 `Fraction::` → 它不是成员，语法错误。
8. 成员和全局同时定义同一个运算符 → 二义性。
9. `operator[]` 只写非 const 版 → const 对象不能下标访问。
10. 构造函数加了 `explicit`，却指望 `2 + f` → 隐式转换失效。

[⬆ 返回目录](#toc)

---

<a id="s13"></a>

## 13. 自测题与答案

**1. `a + b` 写成成员函数，翻译成什么？**

`a.operator+(b)`。

**2. `cout << f` 为什么必须是非成员？**

左操作数是 `cout`，成员函数只能贴在左操作数身上；我们无法给 `std::ostream` 加成员。

**3. `operator+=` 返回什么？为什么不能返回 void？**

返回引用。需要支持 `(a += b) += c` 和 `cout << (a += b)`。

**4. `operator+` 返回什么？为什么不能返回引用？**

返回值。结果是函数内新建的局部对象，返回引用会悬空。

**5. `2 + f` 用成员版 `operator+` 行不行？**

不行。会翻译成 `2.operator+(f)`，`int` 没有这个成员。用全局函数才行（构造函数不能 `explicit`）。

**6. `const Fraction f; f += g;` 行不行？**

不行。`+=` 会改成员，不能是 const 成员函数；const 对象只能调用 const 成员函数。

**7. `operator[]` 为什么要两个版本？**

非 const 对象需要可修改的引用；const 对象只能调用 const 版本，返回 const 引用。

**8. friend 函数类外定义要写什么？**

什么都不加：不写 `friend`，不写 `Fraction::`。

**9. 成员版和非成员版同时定义 `operator+` 会怎样？**

二义性，编译失败（`ambiguous overload`）。

**10. `operator<<` 为什么返回 `os` 而不是 `std::cout`？**

谁传进来就返回谁，否则写文件时会写到屏幕。

**11. `#pragma once` 能解决多个 `.cpp` 的重复定义吗？**

不能。它只管单个 `.cpp` 内的重复包含；跨编译单元的重复定义要靠 `inline`。

**12. 自定义 `concept` 能写在类里吗？**

不能。`concept` 必须定义在命名空间作用域。

[⬆ 返回目录](#toc)

---

<a id="s14"></a>

## 14. 知识树总结

```text
运算符重载
├── 符号 → 函数（operator+）
├── 写在哪
│   ├── 成员：贴左操作数，参数少一个
│   ├── 全局：两边都当参数
│   └── friend：全局 + private 权限
├── 怎么选
│   ├── 强制成员：= [] () ->
│   ├── 强制全局：<< >>
│   ├── 改自己：成员（+= ++）
│   └── 不改：看要不要对称
└── 返回值
    ├── 结果是自己/外面传进来的 → 引用
    └── 结果是函数里新造的 → 值
```

[⬆ 返回目录](#toc)

---

<a id="s15"></a>

## 15. Q&A：笔记里的疑问

**Q：为什么函数必须叫 `operator+`，叫 `add` 不行？**

编译器看到 `+` 只会找 `operator+`。`add` 和 `+` 没有连接关系。想用 `+` 就必须叫这个名字。

**Q：`num_` 和 `rhs.num_` 到底是谁的？**

`num_` 是 `this` 的，也就是点号左边的对象；`rhs.num_` 是右边那个对象的。`f1 + f2` 里，`this = &f1`，`rhs = f2`。

**Q：`explicit` 是什么？**

禁止构造函数隐式转换。加了之后 `2 + f` 不行，因为 `2` 不能自动变成 `Fraction`。

**Q：`, && ||` 要不要专门学？**

不用。知道“能重载但不建议”即可，以后遇到再说。

**Q：friend 是不是破坏封装？**

是受控地开放：钥匙由类自己发，不是别人抢。只给必要的函数，不要滥用。

**Q：为什么类内定义函数不用写 `inline`？**

语言规定类内定义的函数隐式 `inline`，避免多个 `.cpp` 包含头文件时重复定义。

[⬆ 返回目录](#toc)
