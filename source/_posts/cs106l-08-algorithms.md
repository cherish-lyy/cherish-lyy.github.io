---
title: CS106L 08 · 算法（Algorithms）
date: 2026-12-04 17:44:00
tags: [CS106L, C++]
categories: [CS 自学, CS106L]
---

这是 CS106L 算法部分的完整笔记（整理版）：容器与成员函数、常用 STL 算法、remove_if 的陷阱、各类算法的头文件对照表。

<!-- more -->


> 整理说明：
> ① 把「容器 / 成员函数 / 算法」提前（它是理解 remove_if 的前提）
> ② 各节加了跳转链接
> ③ 补了所有算法的头文件对照表
> ④ 修正了 `unique` 的说明
> ⑤ 补了“哪些返回迭代器、哪些不返回”的总表

<a id="toc"></a>

## 目录

- [1. 前提：erase 会让迭代器失效](#s1)
- [2. 先分清：容器、成员函数、算法](#s2)
- [3. 算法库的统一形状 + 头文件](#s3)
- [4. sort + 比较器](#s4)
- [5. stable_partition：按条件分两堆](#s5)
- [6. copy_if + back_inserter](#s6)
- [7. remove_if + erase-remove 惯用法](#s7)
- [8. 成员 find vs std::find](#s8)
- [9. 其他高频算法](#s9)
- [10. 返回值类型总表](#s10)
- [11. C++20 ranges](#s11)
- [12. 自测与练习](#s12)
- [13. 常见疑问 Q&A](#s13)

---

<a id="s1"></a>

## 1. 前提：`erase` 会让迭代器失效

```cpp
std::vector<int> v{1, 2, 3, 4};

for (auto it = v.begin(); it != v.end(); ++it) {
    if (*it == 2) v.erase(it);      // ❌ it 失效，再 ++ 是未定义行为
}
```

**正确写法：**

```cpp
for (auto it = v.begin(); it != v.end(); ) {
    if (*it == 2) it = v.erase(it);   // erase 返回下一个有效位置
    else          ++it;
}
```

| 容器 | `erase` 后哪些迭代器失效 |
|---|---|
| `vector` / `deque` | 删除点**及之后**全部 |
| `list` / `set` / `map` | **只有被删的那个** |

---

<a id="s2"></a>

## 2. 先分清：容器、成员函数、算法

> 这一节是理解第 7 节的前提。

### 2.1 什么是"容器"

**容器 = 装东西的对象。**

```cpp
std::vector<int> v;
std::set<int> s;
std::map<std::string, int> m;
```

**类比：`v` 是一个"箱子"对象，它自己知道：**

| 它能回答 | 函数 |
|---|---|
| 我有几个东西 | `size()` |
| 我的容量多大 | `capacity()` |
| 我的东西在哪 | `begin()` / `end()` |

### 2.2 什么是"成员函数"

**定义在类里面、用 `对象.函数()` 调用的函数。**

```cpp
v.push_back(10);
v.size();
v.erase(v.begin());
```

**`v.erase(...)` 里的 `v.` 很重要：它在说"我要改的是 `v` 这个箱子本身"。**

### 2.3 什么是"非成员函数（算法）"

```cpp
std::remove_if(v.begin(), v.end(), pred);
//            ↑        ↑
//        两个迭代器，不是 v 本身
```

**算法只收到两个"位置"，没有收到 `v` 这个箱子。**

```
v.begin() → 指向第一个元素的迭代器
v.end()   → 指向末尾之后的迭代器
```

**迭代器只知道"位置"，不知道"箱子有多大、归谁管"。**

### 2.4 为什么算法改不了容器大小

```
你（调用者）              算法（remove_if）
    │                         │
    │  给你 begin 和 end       │
    ├────────────────────────>│
    │                         │  在区间里搬东西 ✅
    │                         │  改箱子大小 ❌（它没有箱子）
```

**类比：**

> 你请了一个搬运工（算法），给他两把钥匙：
> "从这头到那头，把东西挪一下。"
> 他能搬东西，但**他不知道房子是谁的，也无权拆墙扩房**。
> **只有房主（容器对象 `v`）才能改房间数量。**

**所以正确做法分两步：**

```cpp
auto newEnd = std::remove_if(v.begin(), v.end(), pred);  // ① 算法搬东西
v.erase(newEnd, v.end());                                 // ② 容器自己删
```

| 谁 | 能做什么 |
|---|---|
| `std::remove_if`（算法） | 移动元素、返回新末尾 |
| `v.erase(...)`（成员函数） | **真正改变容器大小** |

👉 具体见 [第 7 节 remove_if](#s7)

### 2.5 ⭐ 补充：`erase` 必须是成员函数吗？

**`erase` 本身是容器的成员函数。**

**但 C++20 提供了两个"非成员函数"，它们能改容器大小：**

```cpp
#include <vector>

std::erase(v, 2);                                  // 删所有等于 2 的
std::erase_if(v, [](int x){ return x % 2 == 0; }); // 删所有偶数
```

**为什么它们不是成员函数也能改大小？**

> **因为它们收到的是"容器本身"（`vector<int>&`），不是两个迭代器。**

| 函数 | 收到什么 | 能改大小吗 |
|---|---|---|
| `std::remove_if` | 两个迭代器 | ❌ |
| `std::erase_if` | **容器引用** | ✅ |

**`std::erase_if` 内部就是 `erase(remove_if(...))` 的封装。**

### 2.6 "改变元素" vs "改变大小"

| 操作 | 能改元素值 | 能改大小 |
|---|---|---|
| `sort` / `transform` / `reverse` | ✅ | ❌ |
| `remove_if` / `unique` | ✅（搬动） | ❌ |
| `v.erase` | — | ✅ |
| `std::erase_if` | — | ✅ |

---

<a id="s3"></a>

## 3. 算法库的统一形状 + 头文件

### 3.1 统一形状

```cpp
algorithm(first, last, ...);
//        ↑     ↑
//      起点   终点（不含）
```

| 参数 | 含义 |
|---|---|
| `first, last` | 区间 `[first, last)` |
| 第三个参数 | 值 / 谓词 / 输出迭代器 |

### 3.2 ⭐ 头文件对照表（怕漏头文件就看这里）

**不是所有算法都在 `<algorithm>` 里。**

| 头文件 | 有哪些 |
|---|---|
| **`<algorithm>`** | `sort` `stable_sort` `find` `find_if` `count` `count_if` `any_of` `all_of` `none_of` `copy` `copy_if` `transform` `remove` `remove_if` `unique` `partition` `stable_partition` `min_element` `max_element` `minmax_element` `nth_element` `reverse` `rotate` `shuffle` `fill` `for_each` `lower_bound` `upper_bound` `binary_search` `merge` |
| **`<numeric>`** | `accumulate` `iota` `inner_product` `partial_sum` `reduce` |
| **`<iterator>`** | `back_inserter` `ostream_iterator` `istream_iterator` `distance` `advance` `next` `prev` |
| **`<ranges>`** | `views::filter` `views::transform`（C++20） |
| **`<functional>`** | `std::function` `bind` `placeholders` `greater` `less` |
| **`<utility>`** | `pair` `move` `swap` |

**记忆法：**

```
排序/查找/修改类  → <algorithm>
求和/生成数字类   → <numeric>
迭代器适配器     → <iterator>
ranges 管道      → <ranges>
```

---

<a id="s4"></a>

## 4. `sort` + 比较器

```cpp
std::vector<int> v{3, 1, 4, 2};
std::sort(v.begin(), v.end());          // 1 2 3 4
```

### 4.1 自定义类型默认排不了

```cpp
struct Course {
    std::string name;
    double rating;
};

std::sort(v.begin(), v.end());          // ❌ 报几十行错
```

### 4.2 传二元谓词

```cpp
std::sort(v.begin(), v.end(),
          [](const Course& a, const Course& b) {
              return a.rating < b.rating;
          });
```

**比较器语义：**

> **返回 `true` = `a` 应该排在 `b` 前面。**

```cpp
a.rating < b.rating     // 升序
a.rating > b.rating     // 降序
a.name   < b.name       // 按名字
```

### 4.3 ⚠️ 必须严格小于

```cpp
return a.rating <= b.rating;    // ❌ 相等时返回 true，排序会崩
return a.rating <  b.rating;    // ✅
```

---

<a id="s5"></a>

## 5. `stable_partition`：按条件分两堆

```cpp
std::vector<int> v{1, 2, 3, 4, 5, 6};

auto it = std::stable_partition(v.begin(), v.end(),
                                [](int x) { return x % 2 == 0; });

// v = 2 4 6 | 1 3 5
//            ↑ it
```

| 点 | 说明 |
|---|---|
| 满足条件的在前 | 偶数在前 |
| 不满足的在后 | 奇数在后 |
| 相对顺序不变 | 原来谁在前，分完还谁在前 |
| 返回值 | **分界点迭代器** |
| 复杂度 | O(n)，比 `sort` 快 |

---

<a id="s6"></a>

## 6. `copy_if` + `back_inserter`

### 6.1 错误写法

```cpp
std::vector<int> evens;

std::copy_if(v.begin(), v.end(), evens.begin(),
             [](int x) { return x % 2 == 0; });   // ❌ 崩
```

**原因：**

> `evens.begin()` 指向"第 0 个位置"，但容器是空的。
> 算法不会帮你扩容，它只会往后写。

### 6.2 正确写法

```cpp
#include <iterator>

std::copy_if(v.begin(), v.end(),
             std::back_inserter(evens),
             [](int x) { return x % 2 == 0; });
```

**`back_inserter` 是什么：**

> 一个"每写一个就 `push_back` 一个"的迭代器。
> **容器会自动变大。**

| 目标 | 用什么 |
|---|---|
| 已有足够空间 | `dest.begin()` |
| 空容器、追加 | **`std::back_inserter(dest)`** |

---

<a id="s7"></a>

## 7. `remove_if` + erase-remove 惯用法

### 7.1 看起来对的写法

```cpp
std::remove_if(v.begin(), v.end(),
               [](int x) { return x % 2 == 0; });

std::cout << v.size();      // 6  ← 没变小
```

### 7.2 为什么

**`remove_if` 不是容器的成员函数，改不了容器大小（见 [第 2 节](#s2)）。**

**它只做"搬家"：**

```
之前： [1][2][3][4][5][6]
之后： [1][3][5][?][?][?]
       ↑        ↑
     保留的    垃圾区
```

**返回"新逻辑末尾"的迭代器。**

### 7.3 正确写法

```cpp
v.erase(std::remove_if(v.begin(), v.end(),
                       [](int x) { return x % 2 == 0; }),
        v.end());
```

| 步骤 | 作用 |
|---|---|
| ① `remove_if` | 把要删的挪到后面，返回分界点 |
| ② `v.erase(分界点, v.end())` | 真正删除 |

**口诀：**

> **`remove_if` 只搬家，不删除，必须配 `erase`。**

---

<a id="s8"></a>

## 8. 成员 `find` vs `std::find`

```cpp
std::set<int> s{1, 2, 3};

std::find(s.begin(), s.end(), 2);    // O(n)
s.find(2);                            // O(log n)
```

| 容器 | 用什么 |
|---|---|
| `vector` / `list` | `std::find` |
| `set` / `map` | **成员 `s.find`** |

---

<a id="s9"></a>

## 9. 其他高频算法

### 9.1 `transform` —— 逐个变换

```cpp
std::transform(v.begin(), v.end(), v.begin(),
               [](int x) { return x * 2; });
```

**三迭代器版：`transform(输入起点, 输入终点, 输出起点, 函数)`**

### 9.2 `accumulate` —— 累加（`<numeric>`）

```cpp
#include <numeric>

std::vector<int> v{1, 2, 3, 4};
int sum = std::accumulate(v.begin(), v.end(), 0);      // 10
```

**一步步：**

```
初值 0
+ 1 → 1
+ 2 → 3
+ 3 → 6
+ 4 → 10
```

**第三个参数是初值，也决定返回类型：**

| 写法 | 结果 |
|---|---|
| `accumulate(v.begin(), v.end(), 0)` | `int` 10 |
| `accumulate(v.begin(), v.end(), 0.0)` | `double` 10.0 |

**为什么重要：**

```cpp
double avg = std::accumulate(v.begin(), v.end(), 0) / v.size();
//                                                        ↑ 整数除法，得到 2 而不是 2.5

double avg2 = std::accumulate(v.begin(), v.end(), 0.0) / v.size();   // ✅
```

**第四个参数 = 合并方式（默认加法）：**

```cpp
int product = std::accumulate(v.begin(), v.end(), 1,
                              [](int a, int b) { return a * b; });
// 1*1*2*3*4 = 24
```

> 写了 lambda 就按 lambda 的方式合并（这里是乘法），默认才是加法。

### 9.3 `any_of` / `all_of` / `none_of`

```cpp
std::vector<int> v{2, 4, 6};

std::any_of (v.begin(), v.end(), [](int x){ return x > 5; });        // false
std::all_of (v.begin(), v.end(), [](int x){ return x % 2 == 0; });   // true
std::none_of(v.begin(), v.end(), [](int x){ return x < 0; });        // true
```

| 函数 | 问的问题 | 结果 |
|---|---|---|
| `any_of` | 有没有至少一个满足？ | false（没有 >5 的） |
| `all_of` | 是不是全部满足？ | true（全是偶数） |
| `none_of` | 是不是一个都没有满足？ | true（没有负数） |

**和 `count_if` 的区别：**

| | `count_if` | `any_of` |
|---|---|---|
| 返回 | 个数 | `true/false` |
| 会走完吗 | 全部走完 | **找到一个就停**（更快） |

### 9.4 `unique` —— 去相邻重复（修正说明）

```cpp
v.erase(std::unique(v.begin(), v.end()), v.end());
```

#### ⚠️ 修正：`unique` 不是"删"，是"往前覆盖"

```cpp
std::vector<int> a{1, 1, 2, 2, 3};
```

**它的实际过程：**

```
读 1 → 保留 → 写到位置 0
读 1 → 重复 → 跳过
读 2 → 保留 → 写到位置 1
读 2 → 重复 → 跳过
读 3 → 保留 → 写到位置 2

内存：[1][2][3][?][?]
                 ↑ 返回这里（新逻辑末尾）
```

**然后再 `erase` 才真的变小：**

```cpp
a.erase(newEnd, a.end());    // [1][2][3]
```

**所以和 `remove_if` 是同一个套路：算法搬，容器删。**

#### 为什么"只去相邻"

```cpp
std::vector<int> b{1, 2, 1, 2};
```

```
1 和 2 不同 → 保留
2 和 1 不同 → 保留
1 和 2 不同 → 保留

结果：1 2 1 2   ← 没变
```

**两个 `1` 中间隔着 `2`，`unique` 不回头比较。**

#### 想全局去重：先排序

```cpp
std::sort(b.begin(), b.end());                        // 1 1 2 2
b.erase(std::unique(b.begin(), b.end()), b.end());    // 1 2
```

### 9.5 `min_element` / `max_element`

```cpp
std::vector<int> v{3, 9, 1, 7};

auto it = std::max_element(v.begin(), v.end());
std::cout << *it;                              // 9
std::cout << std::distance(v.begin(), it);     // 1
```

**返回"位置"而不是"值"，因为位置更有用（能知道第几个）。**

**空容器要小心：**

```cpp
std::vector<int> empty;
auto it = std::max_element(empty.begin(), empty.end());
// it == empty.end()，不能 *it
```

**同时拿最小和最大：**

```cpp
auto [lo, hi] = std::minmax_element(v.begin(), v.end());
std::cout << *lo << " " << *hi;      // 1 9
```

### 9.6 `nth_element` —— 找第 n 小（O(n)）

```cpp
std::vector<int> v{5, 1, 9, 3, 7};

std::nth_element(v.begin(), v.begin() + 2, v.end());
std::cout << v[2];      // 5
```

**保证：**

> 第 n 个位置上的元素 = 排好序后应该在那里的那个。
> 左边都不大于它，右边都不小于它。

```
排好序：1 3 5 7 9
下标：  0 1 2 3 4
            ↑ 第 2 个（从 0 数）= 5
```

**但 `v` 不一定完全有序**（可能变成 `3 1 5 9 7`）。

**返回 `void`，只改元素位置——和 `sort` 一样。**

**用途：找中位数**

```cpp
std::nth_element(v.begin(), v.begin() + v.size()/2, v.end());
double median = v[v.size()/2];
```

**O(n) 比 `sort` 的 O(n log n) 快。**

---

<a id="s10"></a>

## 10. 返回值类型总表

> 你问的"哪些返回位置、哪些不返回"，看这张表。

| 类别 | 函数 | 返回 |
|---|---|---|
| **查找** | `find` `find_if` `lower_bound` `upper_bound` `search` | **迭代器** |
| **最值** | `min_element` `max_element` | **迭代器** |
| **删除/去重** | `remove` `remove_if` `unique` | **迭代器**（新逻辑末尾） |
| **分区** | `partition` `stable_partition` | **迭代器**（分界点） |
| **成对区间** | `equal_range` `minmax_element` `mismatch` | **pair<迭代器, 迭代器>** |
| **计数** | `count` `count_if` `distance` | **整数** |
| **判断** | `any_of` `all_of` `none_of` `binary_search` `is_sorted` `equal` | **bool** |
| **数值** | `accumulate` | **值**（初值类型） |
| **只改不改大小** | `sort` `stable_sort` `reverse` `shuffle` `fill` `for_each` `nth_element` | **void** |
| **输出类** | `copy` `copy_if` `transform`（三迭代器） | 输出迭代器（一般不用） |

**判断"找到没"时才需要 `it != end()`：**

```cpp
auto it = std::find(...);
if (it != v.end()) { /* 找到 */ }
```

**`remove_if` / `unique` 返回的迭代器不是用来和 `end()` 比的**，而是作为 `erase` 的起点。

---

<a id="s11"></a>

## 11. C++20 ranges（管道写法）

```cpp
#include <ranges>

auto evens = v | std::views::filter([](int x){ return x % 2 == 0; })
               | std::views::transform([](int x){ return x * 10; });
```

**拆开读：**

```
v                        {1,2,3,4,5,6}
  | filter(偶数)   →      2, 4, 6
  | transform(*10) →      20, 40, 60
```

**`|` 就是"把左边结果交给右边"，像水管：**

```
v ──[筛偶数]──> 2,4,6 ──[乘10]──> 20,40,60
```

**遍历：**

```cpp
for (int x : evens) std::cout << x << " ";     // 20 40 60
```

**关键：惰性（lazy）**

```cpp
auto evens = v | views::filter(isEven);   // 此刻没计算
for (int x : evens) { ... }               // 遍历时才算
```

**好处：不创建中间 `vector`，省内存。**

**等价的老写法：**

```cpp
std::vector<int> tmp;
for (int x : v) {
    if (x % 2 == 0) tmp.push_back(x * 10);
}
```

---

<a id="s12"></a>

## 12. 自测与练习

### 自测

1. 为什么算法改不了容器大小？它收到了什么？
2. `std::erase_if` 为什么能改大小？
3. `remove_if` 和 `erase` 各做什么？
4. `unique` 只去相邻的，为什么？怎么全局去重？
5. 哪些算法返回迭代器？哪些返回 void？
6. `accumulate` 的第三个参数为什么影响结果？
7. `nth_element` 和 `sort` 的区别？
8. ranges 的 `|` 是什么？为什么说它"惰性"？

### 练习

1. 用 `sort` 把 `vector<Course>` 按评分降序排。
2. 用 `stable_partition` 把奇偶分成两堆，打印分界点前后。
3. 用 `copy_if` + `back_inserter` 把大于 10 的数复制到新 vector。
4. 用 erase-remove 删除所有负数。
5. 用 `accumulate` 求平均值（注意初值写 `0.0`）。
6. 用 `nth_element` 找 `{5,1,9,3,7}` 的中位数。
7. 用 ranges 把 `{1..6}` 里的奇数乘 100 输出。

---

**一句话总结：**

> **算法只拿到"区间"，所以只能改内容、不能改大小；**
> **要改大小，必须调用容器自己的 `erase`（或 C++20 的 `erase_if`）。**

---

<a id="s13"></a>

## 13. 常见疑问 Q&A

> 这一节收录你读笔记时提出的问题，答案都在前面各节里，这里做了集中整理。

### Q1：什么是“成员函数”？什么是“容器”？

- **容器** = 装东西的对象，如 `vector<int> v`。它自己知道 `size()`、`begin()`。
- **成员函数** = 定义在类里、用 `对象.函数()` 调用的函数，如 `v.push_back()`、`v.erase()`。
- **算法（非成员函数）** = `std::remove_if(v.begin(), v.end(), pred)`，只拿到两个迭代器。

👉 详细见 [第 2 节](#s2)

---

### Q2：为什么算法改不了容器大小？

**因为它只收到两个“位置”（迭代器），没有收到容器对象。**

```cpp
std::remove_if(v.begin(), v.end(), pred);
//            ↑        ↑
//        只有区间，没有 v
```

**迭代器不知道容器有多大，也没有权限改大小。**

👉 详细见 [第 2.4 节](#s2)

---

### Q3：`erase` 必须是成员函数吗？

**`erase` 本身是容器成员函数。**

**但 C++20 有两个非成员函数也能改大小：**

```cpp
std::erase(v, 2);
std::erase_if(v, [](int x){ return x % 2 == 0; });
```

**因为它们收的是“容器本身”（`vector<int>&`），不是迭代器。**

👉 详细见 [第 2.5 节](#s2)

---

### Q4：有没有不是成员函数、但可以改变容器元素的？

**有，很多算法都能改元素值：**

| 函数 | 改元素值 | 改大小 |
|---|---|---|
| `sort` / `transform` / `reverse` | ✅ | ❌ |
| `remove_if` / `unique` | ✅（搬动） | ❌ |
| `v.erase` | — | ✅ |
| `std::erase_if` | — | ✅ |

**关键：改“内容”和改“大小”是两件事。**

👉 详细见 [第 2.6 节](#s2)

---

### Q5：`unique` 的过程是不是写错了？

**是的，原来写“删一个”不准确。**

`unique` 不是删除，而是**把要保留的元素往前覆盖**：

```
a = {1, 1, 2, 2, 3}

读 1 → 写到位置 0
读 1 → 跳过
读 2 → 写到位置 1
读 2 → 跳过
读 3 → 写到位置 2

[1][2][3][?][?]   ← 返回新末尾
```

**然后再 `erase` 才真正变小。**

👉 详细见 [第 9.4 节](#s9)

---

### Q6：`accumulate` 第四个参数写 lambda，就是乘法吧？

**对。**

```cpp
std::accumulate(v.begin(), v.end(), 1,
                [](int a, int b){ return a * b; });   // 乘法
```

**不写第四个参数时，默认是加法。**

👉 详细见 [第 9.2 节](#s9)

---

### Q7：哪些算法返回位置，哪些不返回？

| 返回 | 函数 |
|---|---|
| **迭代器** | `find` `find_if` `min_element` `max_element` `remove_if` `unique` `partition` |
| **pair<迭代器,迭代器>** | `minmax_element` `equal_range` |
| **整数** | `count` `count_if` `distance` |
| **bool** | `any_of` `all_of` `none_of` `binary_search` |
| **值** | `accumulate` |
| **void** | `sort` `reverse` `shuffle` `fill` **`nth_element`** |

👉 完整表见 [第 10 节](#s10)

---

### Q8：`nth_element` 不返回值，只改位置，和 `sort` 一样？

**对，返回 `void`。**

区别是：

| | `sort` | `nth_element` |
|---|---|---|
| 结果 | 全部有序 | 只保证第 n 个就位 |
| 复杂度 | O(n log n) | **O(n)** |

👉 详细见 [第 9.6 节](#s9)

---

### Q9：不同算法在不同头文件，我怕漏，怎么办？

**背这三组就够：**

| 类别 | 头文件 |
|---|---|
| 排序 / 查找 / 修改 | `<algorithm>` |
| 求和 / 生成数字 | **`<numeric>`**（`accumulate` 在这） |
| 迭代器适配器 | **`<iterator>`**（`back_inserter` 在这） |

👉 完整表见 [第 3.2 节](#s3)

---

### Q10：`min_element` 对空容器会怎样？

**返回 `end()`，不能解引用。**

```cpp
std::vector<int> empty;
auto it = std::max_element(empty.begin(), empty.end());
// it == empty.end()

if (it != empty.end()) std::cout << *it;
```

**拿到迭代器，先判断 `!= end()` 再取值。**
