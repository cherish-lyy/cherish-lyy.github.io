---
title: CS106L 10 · 现代 C++ 补充：auto / concepts / ranges
date: 2026-12-08 21:55:00
tags: [CS106L, C++]
categories: [CS 自学, CS106L]
---

这是 CS106L 现代 C++ 补充部分的整理笔记：auto 参数、concepts 约束、ranges 三个主题的实际用法与常见坑。

<!-- more -->


> 这三样是视频里没有展开、但 2026 年的活动和作业会用到的东西。
>
> 要求：**auto 参数和 ranges 会看会写；concepts 看懂即可。**

<a id="toc"></a>

## 目录

| # | 小节 |
|---|---|
| 1 | [auto 参数（C++20）](#s1) |
| 2 | [concepts 概念（C++20）](#s2) |
| 3 | [ranges 与 views（C++20）](#s3) |
| 4 | [三者关系](#s4) |
| 5 | [速查表](#s5) |
| 6 | [常见错误](#s6) |
| 7 | [自测题与答案](#s7) |
| 8 | [Q&A](#s8) |

---

<a id="s1"></a>

## 1. auto 参数（C++20）

### 是什么

把函数参数的类型写成 `auto`，让编译器自己推断。

```cpp
void print(auto x) {
    std::cout << x << "\n";
}

print(42);        // T = int
print(3.14);      // T = double
print("hi");      // T = const char*
print('c');       // T = char
```

### 它等价于什么

编译器把它展开成模板：

```cpp
template <typename T>
void print(T x) { ... }
```

所以：

> **auto 参数 = 简写的函数模板**，不是“一个函数处理所有类型”。

每种类型都会生成一份独立的函数：

```text
print<int>、print<double>、print<const char*>
```

### 三种出现的地方

| 地方 | 标准 | 例子 |
|---|---|---|
| lambda 参数 | **C++14** | `[](auto x){ return x * 2; }` |
| 普通函数参数 | **C++20** | `void f(auto x)` |
| 带约束的 auto | **C++20** | `void f(std::integral auto x)` |

第三种等价于：

```cpp
template <std::integral T>
void f(T x);
```

**这是最容易记混的一组：lambda 的 auto 是 C++14，普通函数的 auto 是 C++20。**

### 什么时候用

| 场景 | 用不用 |
|---|---|
| 写小工具、快速验证 | ✅ |
| lambda 参数 | ✅ 常用 |
| 团队项目有人用 C++17 | ❌ 写显式模板更稳 |
| 需要清楚的接口文档 | ⚠️ 显式模板更清楚 |

### 坑

**① 不能用于虚函数**

```cpp
virtual void f(auto x);   // ❌ 虚函数不能是模板
```

**② 不能当普通函数取地址**

```cpp
void f(auto x) {}

auto p1 = &f;        // ❌ f 是模板，没有确定类型
auto p2 = &f<int>;   // ✅ 取某个具体实例的地址
```

**③ 代码膨胀**

```cpp
print(1); print(1.0); print("a"); print('c');
// 生成 4 份独立的函数
```

大函数 + 很多类型，会让可执行文件变大。

**④ 和普通函数重载**

```cpp
void f(auto x);
void f(int x);

f(1);    // ✅ 非模板优先，调用 void f(int)
```

[⬆ 返回目录](#toc)

---

<a id="s2"></a>

## 2. concepts 概念（C++20）

### 解决什么问题

模板的要求是“隐式”的：

```cpp
template <typename T>
T maxOf(T a, T b) { return (a < b) ? b : a; }
```

签名里看不出“T 必须能用 `<` 比较”。

调用错了：

```cpp
struct Grape {};
maxOf(Grape{}, Grape{});
```

报错几百行，指向标准库深处。

concepts 就是**把要求写出来**。

### 定义语法

```cpp
template <typename T>
concept Printable = requires(std::ostream& os, const T& value) {
    os << value;
};
```

拆开：

| 部分 | 意思 |
|---|---|
| `template <typename T>` | 待定的类型 |
| `concept Printable =` | 名字 |
| `requires(...) { ... }` | 要满足的条件 |

| 部分 | 意思 |
|---|---|
| `requires(参数)` | “假设给我这些参数” |
| `{ 表达式; }` | “检查这句话能不能编译” |
| 结果 | 能编译 → `true`，不能 → `false` |

**它不执行代码，只在编译期检查。**

### 用在哪里

```cpp
template <Printable T, Printable U>
void printTwo(T a, U b) { ... }
```

等价于：

```cpp
template <typename T, typename U>
    requires Printable<T> && Printable<U>
void printTwo(T a, U b) { ... }
```

### 标准库已有的 concepts

```cpp
#include <concepts>
```

| concept | 含义 |
|---|---|
| `std::integral<T>` | 整数 |
| `std::floating_point<T>` | 浮点 |
| `std::totally_ordered<T>` | 能用 `< > <= >= ==` |
| `std::same_as<T, U>` | 两个类型一样 |
| `std::convertible_to<T, U>` | 能转换 |
| `std::invocable<F, Args...>` | 能调用 |

```cpp
template <std::integral T>
T twice(T x) { return x * 2; }

twice(5);        // ✅
twice(3.14);     // ❌ constraints not satisfied
```

### 组合 concepts

```cpp
template <typename T>
concept Number = std::integral<T> || std::floating_point<T>;
```

### 检查返回类型（进阶）

```cpp
template <typename T>
concept HasSize = requires(T t) {
    { t.size() } -> std::convertible_to<std::size_t>;
};
```

`{ 表达式 } -> 概念` 表示：不仅要能编译，返回值还要满足后面的概念。

### 报错对比

没有 concept：

```text
no match for 'operator<'
（后跟 200 行模板展开）
```

有 concept：

```text
error: constraints not satisfied
note: the required expression 'os << value' is invalid
```

### 两条硬规则

**① `concept` 右边必须是能算出 `true/false` 的表达式**

```cpp
concept C = int;               // ❌ int 是类型，不是 bool
using C = int;                 // ✅ 这才是类型别名

template <typename T>
concept C = std::is_integral_v<T>;   // ✅
```

**② `concept` 必须写在命名空间作用域**

不能写在类里，也不能写在函数里。

### 什么时候用

| 场景 | 用不用 |
|---|---|
| 写库、公共接口 | ✅ |
| 写业务代码 | ⚠️ 很少需要 |
| 学习阶段 | 看懂就行 |
| 面试 | 可能问“concepts 是什么” |

[⬆ 返回目录](#toc)

---

<a id="s3"></a>

## 3. ranges 与 views（C++20）

### 解决什么问题

老写法：算法 + 迭代器，很啰嗦。

```cpp
std::sort(v.begin(), v.end());
std::find(v.begin(), v.end(), 42);
```

每次都要写两遍 `v`。

ranges 版本：直接传容器。

```cpp
std::ranges::sort(v);            // 不用 begin/end
std::ranges::find(v, 42);        // 返回迭代器
std::ranges::count(v, 42);       // 返回整数
```

能这么写，是因为 `vector` 满足 `std::ranges::range` 概念。

### 头文件分工（容易记混）

| 你要的东西 | 只需要 |
|---|---|
| `std::ranges::sort / find / count` | `<algorithm>` |
| `std::views::filter / transform / take` | `<ranges>` |

```cpp
#include <algorithm>   // ranges 算法
#include <ranges>      // views
```

> `std::ranges::sort` 归 `<algorithm>` 管，不是 `<ranges>`。

### views：惰性视图

```cpp
auto evens = v
    | std::views::filter([](int x){ return x % 2 == 0; })
    | std::views::transform([](int x){ return x * 10; });
```

读法：

```text
v  ──filter(偶数)──>  2,4,6  ──transform(*10)──> 20,40,60
```

`|` 就是把左边的结果交给右边，像水管。

### 常用 views

| view | 作用 |
|---|---|
| `views::filter(pred)` | 筛选 |
| `views::transform(f)` | 变换 |
| `views::take(n)` | 取前 n 个 |
| `views::drop(n)` | 跳过前 n 个 |
| `views::reverse` | 反转 |
| `views::iota(a, b)` | 生成 a..b-1 |

组合：

```cpp
auto result = v
    | views::filter(isEven)
    | views::transform([](int x){ return x * 10; })
    | views::take(2);

for (int x : result) std::cout << x << " ";
// 20 40
```

### 关键：惰性（lazy）

```cpp
auto evens = v | views::filter(isEven);   // 此刻什么都没算
for (int x : evens) { ... }               // 遍历时才逐个计算
```

好处：

- 不创建中间 `vector`
- 省内存
- 能处理很大的数据

### 坑：view 不拥有数据

```cpp
auto makeView() {
    std::vector<int> v{1, 2, 3, 4};
    return v | views::filter(isEven);   // ❌ v 销毁，view 悬空
}
```

三条规则：

1. view 不拥有数据，只记录“去哪拿”。
2. 原容器必须活得比 view 长。
3. 原容器是临时对象 → 表达式一结束就悬空。

### 想存进 vector

```cpp
std::vector<int> out;
for (int x : evens) out.push_back(x);
```

C++23：

```cpp
auto out = evens | std::ranges::to<std::vector>();
```

### 返回值不统一

| 函数 | 返回 |
|---|---|
| `ranges::sort(v)` | `void`（原地排序） |
| `ranges::find(v, x)` | 迭代器（找不到 = `v.end()`） |
| `ranges::count(v, x)` | 整数 |

[⬆ 返回目录](#toc)

---

<a id="s4"></a>

## 4. 三者关系

```text
auto 参数   →  少写一点模板
concepts    →  给模板加“要求”
ranges      →  算法接口更好用
```

共同目标：让泛型编程更好写、更好读。

| 特性 | 解决的问题 | 掌握程度 |
|---|---|---|
| auto 参数 | 模板语法啰嗦 | ✅ 会用 |
| concepts | 报错看不懂、要求不明确 | ⭐ 看懂即可 |
| ranges | 迭代器成对出现太啰嗦 | ✅ 会用 filter/transform |

[⬆ 返回目录](#toc)

---

<a id="s5"></a>

## 5. 速查表

| 我想干的事 | 写法 |
|---|---|
| 泛型 lambda | `[](auto x) { ... }` |
| 泛型函数（C++20） | `void f(auto x)` |
| 限定整数 | `template <std::integral T>` |
| 自定义要求 | `concept X = requires(...) { ...; };` |
| 排序 | `std::ranges::sort(v)` |
| 筛选 | `v \| views::filter(p)` |
| 变换 | `v \| views::transform(f)` |
| 取前 n | `... \| views::take(n)` |
| 结果转 vector（C++23） | `... \| std::ranges::to<std::vector>()` |

[⬆ 返回目录](#toc)

---

<a id="s6"></a>

## 6. 常见错误

1. 以为 `void f(auto x)` 在 C++17 能编译 → 它需要 **C++20**。
2. 以为 `[](auto x){...}` 需要 C++20 → 它 **C++14** 就有。
3. 把 `concept C = int;` 当成类型别名 → 应该是 `using C = int;`。
4. 以为 `std::ranges::sort` 需要 `<ranges>` → 它只需要 `<algorithm>`。
5. 把 view 返回给调用者，而原容器是局部变量 → 悬空。
6. 以为 view 会立刻计算 → 它是惰性的，遍历时才计算。

[⬆ 返回目录](#toc)

---

<a id="s7"></a>

## 7. 自测题与答案

**1. `void f(auto x);` 在 C++17 下能编译吗？**

不能。普通函数的 auto 参数是 C++20 特性。

**2. `[](auto x){ return x; }` 在 C++14 下能编译吗？**

能。泛型 lambda 是 C++14 引入的。

**3. `concept C = int;` 合法吗？**

不合法。concept 右边必须是能算出 bool 的表达式；`int` 是类型。类型别名用 `using C = int;`。

**4. `std::ranges::sort(v);` 需要哪个头文件？**

`<algorithm>`。`<ranges>` 管的是 views 和 range 概念。

**5. 下面这个 view 安全吗？**

```cpp
auto getEvens() {
    std::vector<int> v{1, 2, 3, 4};
    return v | std::views::filter([](int x){ return x % 2 == 0; });
}
```

不安全。`v` 是局部变量，函数返回后销毁，view 悬空。

**6. `views::filter` 会立刻遍历容器吗？**

不会。它是惰性的，遍历 view 时才计算。

**7. C++23 里怎么把 view 的结果存进 vector？**

```cpp
auto out = view | std::ranges::to<std::vector>();
```

**8. concept 能定义在类里面吗？**

不能，必须在命名空间作用域。

[⬆ 返回目录](#toc)

---

<a id="s8"></a>

## 8. Q&A

**Q：为什么 `auto` 参数不能用于虚函数？**

虚函数依赖运行时的虚表，而模板是按类型在编译期生成代码的。两者机制冲突。

**Q：concepts 和 `static_assert` 有什么区别？**

`static_assert` 是函数体里的检查；concept 写在接口上，调用时就参与重载决议，报错更早、更清楚。

**Q：view 和 vector 有什么本质区别？**

`vector` 拥有数据；view 不拥有，只引用。view 的赋值、拷贝都很便宜，但必须保证原数据活着。

**Q：`std::ranges::sort` 和 `std::sort` 有什么区别？**

功能一样，ranges 版直接收容器，不用写 `begin()` / `end()`，并且能配合 views 使用。

**Q：这些现代特性在 CS106L 作业里必须用吗？**

不强制。A4 里 ranges 会很顺手；concepts 只要看懂别人的代码。

[⬆ 返回目录](#toc)
