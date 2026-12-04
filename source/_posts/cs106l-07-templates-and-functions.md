---
title: CS106L 07 · 模板与函数（Templates and Functions）
date: 2026-12-04 16:00:00
tags: [CS106L, C++]
categories: [CS 自学, CS106L]
---

这是 CS106L 模板与函数部分的完整笔记（整理版）：模板参数推导、函数模板与普通函数的关系、泛型编程如何与算法配合。

<!-- more -->


> 整理说明：保留你的结构和内容，修正笔误、去掉重复、补上原先空着的第 14–18 节。

<a id="toc"></a>

## 目录

- [1. 编译到底在干什么](#s1)
- [2. 终端常用命令](#s2)
- [3. 隐式接口：完整清单](#s3)
- [4. 模板报错怎么读](#s4)
- [5. C++20 的 concepts](#s5)
- [6. 三种“限制类型”的方式](#s6)
- [7. 谓词 predicate](#s7)
- [8. count_if](#s8)
- [9. 函数指针方案的问题](#s9)
- [10. lambda 是什么](#s10)
- [11. 捕获列表](#s11)
- [12. 参数 / 返回类型 / 函数体](#s12)
- [13. mutable](#s13)
- [14. lambda 是对象：std::function](#s14)
- [15. 常见坑汇总](#s15)
- [16. 自测](#s16)
- [17. 常见疑问 Q&A](#s17)

---

<a id="s1"></a>

## 1. 编译到底在干什么

```powershell
g++ -std=c++20 main.cpp -o main.exe
```

| 部分 | 意思 |
|---|---|
| `g++` | 用哪个编译器 |
| `-std=c++20` | 用哪个标准（不写会用很老的默认值） |
| `main.cpp` | 源文件 |
| `-o main.exe` | 输出的程序名 |

```powershell
.\main.exe
```

Windows 写 `.\`，Linux/macOS 写 `./`。

---

<a id="s2"></a>

## 2. 终端常用命令

| 命令 | 作用 | 例子 |
|---|---|---|
| `mkdir` | 建文件夹 | `mkdir code` |
| `ls` / `dir` | 列出文件 | `dir` |
| `rm` | 删文件 | `rm a.txt` |
| `rm -r` | 删文件夹（递归） | `rm -r code` |
| `rm -rf` | 强制删除，不询问 | `rm -rf code` ⚠️ |

⚠️ **两条禁令：**

```bash
rm -rf /          # ❌ 删系统
sudo rm -rf ...   # ❌ 管理员权限删，更危险
```

**规则：`rm -rf` 只在你自己的文件夹里用；`sudo` 别乱用。**

---

<a id="s3"></a>

## 3. 隐式接口：完整清单

**模板函数体里用了什么操作，就要求类型支持什么。**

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

**这段隐含 5 条要求：**

| # | 代码 | 要求 |
|---|---|---|
| 1 | `it != last` | 迭代器能比较 |
| 2 | `++it` | 迭代器能前进 |
| 3 | `*it` | 迭代器能解引用 |
| 4 | `*it == value` | 元素能比较相等 |
| 5 | `Iterator` 按值传 | 迭代器能复制 |

### 第 5 条最容易忽略

```cpp
std::ifstream in("a.txt");
count(in, in, 0);        // ❌ 流不能复制
```

**流代表打开的文件，复制没有意义，所以禁止复制。**
**而 `count` 的参数按值传递 → 要复制 → 编译失败。**

---

<a id="s4"></a>

## 4. 模板报错怎么读

```cpp
count("abc", "def", 1);      // 类型全错
```

**报错可能几十上百行**，因为编译器把所有候选都试一遍，全失败就全打印。

**只看三处：**

```
error: no match for 'operator==' ...
   ↑ ① 什么操作失败了

note: in instantiation of 'int count<...>(...)' [with ...]
   ↑ ② 哪个模板、什么类型

note: required from here
      main.cpp:42:5      ← ③ 你自己的哪一行
```

**规则：在几百行里找 `main.cpp` 的行号。**

---

<a id="s5"></a>

## 5. C++20 的 concepts

```cpp
#include <concepts>
#include <iterator>

template <std::input_iterator It, typename T>
    requires std::equality_comparable_with<std::iter_value_t<It>, T>
int count(It first, It last, const T& value) { ... }
```

| 部分 | 要求 |
|---|---|
| `std::input_iterator It` | `It` 必须是输入迭代器（`++`、`*`、`!=`） |
| `equality_comparable_with` | 元素必须能和 `value` 比较 |

**报错变成：**

```
error: constraints not satisfied
note: the required expression '(*it == value)' is invalid
```

**你会读就行，不用会写。**

---

<a id="s6"></a>

## 6. 三种“限制类型”的方式

| 方式 | 写在哪 | 报错友好度 |
|---|---|---|
| 什么都不写 | — | ❌ 一堆模板错误 |
| 注释 | `// 要求 T 支持 <` | ❌ 编译器不看 |
| `static_assert` | 函数体第一行 | ⚠️ 中等 |
| `concepts` | 签名里 | ✅ 最好 |

---

<a id="s7"></a>

## 7. 谓词 predicate

**谓词 = 返回 `true` / `false` 的函数。**

```cpp
bool isEven(int x) { return x % 2 == 0; }
```

| 特点 | 说明 |
|---|---|
| 返回 `bool` | 真/假 |
| 通常接收一个元素 | `isEven(4)` |
| 可调用 | 像普通函数 |

**类比：一个筛子——给它东西，它回答“要/不要”。**

**一元 vs 二元：**

| 名字 | 参数个数 | 用在哪 |
|---|---|---|
| 一元谓词 | 1 | `count_if`、`find_if` |
| 二元谓词 | 2 | `sort` 比较器 |

---

<a id="s8"></a>

## 8. `count_if`

```cpp
template <typename Iterator, typename Pred>
int count_if(Iterator first, Iterator last, Pred p) {
    int n = 0;
    for (auto it = first; it != last; ++it) {
        if (p(*it)) ++n;          // 把元素交给谓词判断
    }
    return n;
}
```

```cpp
#include <algorithm>

std::vector<int> v{1, 2, 3, 4, 5, 6};
std::cout << std::count_if(v.begin(), v.end(), isEven);    // 3
```

| | `count` | `count_if` |
|---|---|---|
| 第三个参数 | 一个值 | 一个函数 |
| 判断 | `*it == value` | `p(*it)` |
| 能力 | 只等于 | 任意条件 |

---

<a id="s9"></a>

## 9. 函数指针方案的问题

```cpp
bool lessThan5(int x)   { return x < 5; }
bool lessThan100(int x) { return x < 100; }
```

**每换一个阈值就多写一个函数。**

**为什么不能把阈值传进去：**

```cpp
p(*it)      // count_if 只传一个参数
```

**写成两个参数就编译不过：**

```
too few arguments to function call, expected 2, have 1
```

**两个问题：**

1. 必须单独写函数
2. 无法捕获外部变量（阈值只能写死）

---

<a id="s10"></a>

## 10. lambda 是什么

**写在表达式里的匿名函数。**

```cpp
[](int x) { return x < 5; }
```

```cpp
std::count_if(v.begin(), v.end(), [](int x) { return x < 5; });
```

**它本身是一个“值”，可以直接当参数传。**

---

<a id="s11"></a>

## 11. 捕获列表

**lambda 的函数体是独立作用域，看不到外面的局部变量。**

```cpp
int limit = 5;
auto f = [](int x) { return x < limit; };    // ❌ 'limit' is not captured
```

```cpp
auto f = [limit](int x) { return x < limit; };   // ✅
```

### 五种写法

| 写法 | 意思 | 类比 |
|---|---|---|
| `[]` | 什么都不带 | 空手出门 |
| `[x]` | 带一份副本 | 拍照带走 |
| `[&x]` | 带地址 | 带上钥匙 |
| `[=]` | 全部按值 | 搬家式打包（不推荐） |
| `[&]` | 全部按引用 | 全部钥匙（危险） |

⚠️ **原笔记笔误：把“家里”写成了“jailing”。**

### 按值 vs 按引用

```cpp
int a = 10;
auto byValue = [a]()  { return a; };
auto byRef   = [&a]() { return a; };

a = 99;
std::cout << byValue();    // 10
std::cout << byRef();      // 99
```

```
按值：  [ 10 ]        ← 副本
按引用：[ &a ] ───→ [ 99 ]
```

### 循环里的坑

```cpp
for (int i = 0; i < 3; ++i)
    fs.push_back([&i]() { std::cout << i; });   // ❌ 输出 333

for (int i = 0; i < 3; ++i)
    fs.push_back([i]() { std::cout << i; });    // ✅ 输出 012
```

---

<a id="s12"></a>

## 12. 参数 / 返回类型 / 函数体

### 参数列表

```cpp
auto hi    = []() { std::cout << "hi"; };
auto hi2   = []   { std::cout << "hi"; };       // 无参数可省括号
auto add   = [](int a, int b) { return a + b; };
auto twice = [](auto x) { return x * 2; };      // C++14 起
```

**lambda 的 `auto` 参数等价于模板参数：**

```cpp
// 概念上
template <typename T>
auto f(T x) { return x; }
```

**普通函数能不能写 `auto` 参数？**

| 标准 | `void f(auto x)` |
|---|---|
| C++11 / 14 / 17 | ❌ 不允许 |
| **C++20** | ✅ 允许，但等价于 `template <typename T> void f(T x)` |

> ⚠️ 所以严格说：C++20 里 `void f(auto x)` 虽然能写，
> 但它**已经变成模板**，不是普通函数。
> lambda 的 `auto` 参数从 C++14 起就合法，原理相同。

### 返回类型

```cpp
auto f = [](int x) { return x * 2; };            // 自动推断
auto g = [](int x) -> bool { return x > 0; };    // 显式写
```

**必须写的情况：**

| 情况 | 原因 |
|---|---|
| 想明确表达 | 谓词写 `-> bool` 更清楚 |
| 返回类型会被推断错 | 多个 `return` 类型不同 |
| 返回引用 | 不写会返回副本 |

### 函数体

**和普通函数一样：局部变量、if、for、多条 return。**

**必须保证所有路径都有返回值：**

```cpp
auto f = [](int x) {
    if (x > 0) return 1;
    return 0;              // ✅
};
```

---

<a id="s13"></a>

## 13. `mutable`

### 为什么不能改

```cpp
int count = 0;
auto f = [count]() { count++; };    // ❌
```

**报错：**

```
increment of read-only variable 'count'
```

**因为 lambda 的 `operator()` 默认是 `const`：**

```cpp
class Closure {
    int count;
public:
    void operator()() const {    // const
        count++;                  // ❌ 不能改成员
    }
};
```

### `mutable` 去掉那个 const

```cpp
auto g = [count]() mutable { count++; return count; };
```

```cpp
class Closure {
    int count;
public:
    void operator()() {          // 没有 const
        count++;                  // ✅
    }
};
```

### 三个事实

```cpp
int count = 0;

auto f = [count]() mutable { return ++count; };
f(); f(); f();                 // 1 2 3
std::cout << count;            // 0  ← 外面不变

auto g = [&count]() { return ++count; };
g(); g();
std::cout << count;            // 2  ← 外面变了（不需要 mutable）
```

| 捕获方式 | 改外部 | 需要 mutable |
|---|---|---|
| `[x]` | ❌ | ✅（但只改副本） |
| `[&x]` | ✅ | ❌ |

### 有状态的 lambda

```cpp
auto counter = [n = 0]() mutable { return ++n; };
counter();    // 1
counter();    // 2
```

### 坑

```cpp
const auto f = [x = 0]() mutable { return ++x; };
f();          // ❌ const 对象不能调用非 const 成员函数
```

**用了 `mutable`，就别写 `const auto`。**

---

<a id="s14"></a>

## 14. lambda 是对象：`std::function`

### 为什么 lambda 不是函数指针

```cpp
auto f = [](int x) { return x * 2; };
```

**`f` 是一个对象（闭包），不是函数指针。**

**它的类型是编译器生成的，名字你不知道，所以只能用 `auto`。**

### 问题：`auto` 的类型写不进容器

```cpp
std::vector<???> fs;      // 写不出来
```

**两个 lambda 的类型甚至不一样：**

```cpp
auto a = [](int x) { return x; };
auto b = [](int y) { return y; };
// decltype(a) != decltype(b)
```

### `std::function` 是什么

**一个“通用函数包装器”，能装任何签名相同的可调用对象。**

```cpp
#include <functional>

std::function<int(int)> f;      // 接收 int、返回 int 的函数
```

**读法：**

```cpp
std::function< 返回类型(参数类型列表) >
```

| 例子 | 意思 |
|---|---|
| `std::function<int(int)>` | 收 1 个 int，返回 int |
| `std::function<bool(int)>` | 谓词 |
| `std::function<void()>` | 无参数、无返回 |
| `std::function<int(int,int)>` | 收 2 个 int |

### 用法

```cpp
std::function<int(int)> f = [](int x) { return x * 2; };
std::cout << f(5);      // 10

f = [](int x) { return x + 1; };    // 可以换
std::cout << f(5);      // 6
```

**存进容器：**

```cpp
std::vector<std::function<int(int)>> fs;
fs.push_back([](int x) { return x + 1; });
fs.push_back([](int x) { return x * 2; });

for (auto& f : fs) std::cout << f(10) << " ";   // 11 20
```

### 代价

| 方式 | 速度 | 灵活性 |
|---|---|---|
| `auto` / 模板参数 | 最快（可内联） | 类型固定 |
| `std::function` | 慢一些（间接调用，可能堆分配） | 可存任意可调用对象 |

**规则：**

> **能直接用 `auto` 就別用 `std::function`。**
> **需要“存起来 / 换实现 / 放进容器”时才用它。**

---

<a id="s15"></a>

## 15. 常见坑汇总

| ❌ 错误 | ✅ 正确 | 原因 |
|---|---|---|
| `[](int x){ return x < limit; }` | `[limit](int x){...}` | 没捕获 |
| `[count](){ count++; }` | `[count]() mutable { count++; }` | 副本只读 |
| 以为 mutable 能改外面 | `[&count](){ count++; }` | mutable 只改副本 |
| `const auto f = [...]() mutable {...}` | `auto f = ...` | const 对象调不了非 const 函数 |
| 循环里 `[&i]` | `[i]` | 全指向同一个 i |
| `[&x]` 存起来后用 | 保证 x 活得更久 | 悬垂引用 |
| `p(*it)` 传两个参数 | 谓词只能用捕获 | `count_if` 只传一个 |

---

<a id="s16"></a>

## 16. 自测

1. `count` 的 5 条隐含要求是什么？
2. 模板报错应该看哪三处？
3. `concepts` 解决什么问题？
4. 一元谓词和二元谓词分别用在哪？
5. 为什么普通函数不能替代 lambda 传阈值？
6. `[]` / `[x]` / `[&x]` 的区别？
7. `mutable` 改的是谁？外面会变吗？
8. `const auto f = [...]() mutable {...}` 为什么错？
9. `std::function<int(int)>` 是什么意思？
10. 什么时候该用 `std::function`，什么时候用 `auto`？

---

<a id="s17"></a>

## 17. 常见疑问 Q&A

### Q1：捕获列表和参数列表不是一样吗？

**不一样，是两个入口。**

| | `[]` 捕获 | `()` 参数 |
|---|---|---|
| 值从哪来 | 外层变量（创建时） | 调用者（每次调用） |
| 要写类型吗 | ❌ | ✅ |
| 何时确定 | lambda 创建时 | 每次调用 |
| 类比 | 出门前装背包 | 见面时递给它 |

```cpp
int limit = 10;
auto f = [limit](int x) { return x < limit; };
//        ↑ 固定      ↑ 每次不同
```

**为什么谓词只能有一个参数？** 因为 `count_if` 内部只调用 `p(*it)`，
塞不进第二个参数，所以额外配置必须走捕获。

---

### Q2：“非 const”就是全局变量吗？

**不是，这是三个互不相关的概念。**

| 概念 | 取值 |
|---|---|
| 作用域 | 局部 / 全局 |
| 可变性 | `const` / 非 `const` |
| 字面量 | `5`、`"abc"`（不是变量） |

| 声明 | 在哪 | 能改吗 |
|---|---|---|
| `int x = 0;`（函数内） | 局部 | ✅ |
| `const int x = 0;` | 局部 | ❌ |
| `int g = 0;`（函数外） | 全局 | ✅ |
| `const int G = 0;` | 全局 | ❌ |

> **全局变量也可以是 `const`；局部变量也可以非 `const`。**

---

### Q3：`count++;` 为什么报错？它不是没有语法错误吗？

**语法没错，是语义错误（const 检查）。**

```cpp
int count = 0;
auto f = [count]() { count++; };   // ❌
```

```
error: increment of read-only variable 'count'
```

**原因：** lambda 的 `operator()` 默认是 `const`，捕获的副本是成员，
在 `const` 成员函数里只能读不能写。

```cpp
class Closure {
    int count;
public:
    void operator()() const { count++; }   // ❌ 同样的错误
};
```

**区分：**

| 类型 | 例子 |
|---|---|
| 语法错误 | `int x = ;` |
| 语义错误 | 给 const 变量赋值、`count++` |

---

### Q4：`mutable` 到底是什么？

**把 lambda 的 `operator()` 从 `const` 变成非 `const`。**

```cpp
auto g = [count]() mutable { count++; };
```

```cpp
class Closure {
    int count;
public:
    void operator()() { count++; }    // 没有 const 了
};
```

**要点：**

- `mutable` 改的是**副本**，外面的变量不变
- 想改外面 → 用 `[&count]`，**不需要** `mutable`
- 有状态的小工具：`[n = 0]() mutable { return ++n; }`

---

### Q5：`const auto f = [...]() mutable {...}` 为什么错？

**因为两个 const 冲突了：**

```cpp
const auto f = [x = 0]() mutable { return ++x; };
//  ↑ 对象是 const        ↑ 函数是非 const
```

**规则：const 对象只能调用 const 成员函数。**

| lambda | 对象 | 能调用吗 |
|---|---|---|
| `[x](){}` | `auto f` | ✅ |
| `[x](){}` | `const auto f` | ✅ |
| `[x]() mutable {}` | `auto f` | ✅ |
| `[x]() mutable {}` | `const auto f` | ❌ |

> **用了 `mutable`，就别写 `const auto`。**

---

### Q6：`std::function` 相当于 `auto` 吗？签名相同是什么意思？

**不等价。**

| | `auto` | `std::function<R(Args...)>` |
|---|---|---|
| 类型 | 每个 lambda 独有 | 固定一个类型 |
| 放进容器 | ❌ | ✅ |
| 换实现 | ❌ | ✅ |
| 速度 | 最快（可内联） | 慢一些（间接调用） |

**“签名” = 返回类型 + 参数类型列表**（不看参数名）。

| 函数 | 签名 |
|---|---|
| `int add(int a, int b)` | `int(int, int)` |
| `[](int x) { return x * 2; }` | `int(int)` |
| `void hello()` | `void()` |

**“签名相同” = 能用这些参数调用、返回值能转过去：**

```cpp
std::function<int(int)> f;
f = [](int x) { return x * 2; };      // ✅
f = [](int x) { return x > 0; };      // ✅ bool 能转 int
f = [](std::string s) { return 0; };  // ❌ 不能用 int 调用
```

**语法注意：** `std::function<()>` 是错的，必须写 `std::function<void()>`。

---

### Q7：`auto` 参数和“普通函数不能有 auto 参数”矛盾吗？

**那句话只对 C++17 及以前成立。**

| 标准 | `void f(auto x)` |
|---|---|
| C++11/14/17 | ❌ |
| **C++20** | ✅，但等价于 `template <typename T> void f(T x)` |

**所以 C++20 里它已经是“模板”，不是普通函数。**

lambda 的 `auto` 参数（C++14 起）原理相同：编译器把参数变成模板参数。

---

### Q8：为什么按值捕获改不了外面？

```cpp
int x = 0;
auto f = [x]() mutable { x++; };
f();
std::cout << x;      // 0
```

**因为捕获的是副本：**

```
外部 x:  [ 0 ]
lambda:  [ 0 ]  ← mutable 改的是这里
```

**想改外面 → `[&x]`。**

---

### Q9：循环里 `[&i]` 为什么输出 333？

```cpp
for (int i = 0; i < 3; ++i)
    fs.push_back([&i]() { std::cout << i; });
```

**三个 lambda 都存着同一个 `i` 的地址，循环结束时 `i == 3`。**

```
按引用：f1 → &i ← f2 ← f3
按值  ：f1 存 0，f2 存 1，f3 存 2
```

**改法：`[i]`。**

---

### Q10：为什么 `count_if` 的谓词只能有一个参数？

**因为它是这么调用的：**

```cpp
p(*it)      // 只传一个元素
```

**你的谓词如果要两个参数，编译报错：**

```
too few arguments to function call, expected 2, have 1
```

**额外信息（阈值、计数器）必须用捕获带进去。**
