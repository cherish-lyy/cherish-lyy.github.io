---
title: CS106L 09 · 类与 const 正确性（Classes and Const Correctness）
date: 2026-12-07 17:00:00
tags: [CS106L, C++]
categories: [CS 自学, CS106L]
---

这是 CS106L 类与 const 正确性部分的完整笔记（整理版）：类的设计、构造函数、const 成员函数，以及按值 / 按引用传参的取舍。

<!-- more -->


> 整理说明：修正代码块里的拼写/全角符号错误；补上「继承」一节（活动里用到的）。

<a id="toc"></a>

## 目录

- [1. 类是什么](#s1)
- [2. .h 和 .cpp 的分工](#s2)
- [3. public / private：封装](#s3)
- [4. 构造函数与初始化列表](#s4)
- [5. 析构函数](#s5)
- [6. 完整例子：BankAccount](#s6)
- [7. 常见错误](#s7)
- [8. 为什么需要 const](#s8)
- [9. const 成员函数](#s9)
- [10. const 对象](#s10)
- [11. const 成员变量](#s11)
- [12. const 指针](#s12)
- [13. const 迭代器](#s13)
- [14. const 与 auto](#s14)
- [15. 设计原则](#s15)
- [16. #pragma once](#s16)
- [17. 完整例子：Student](#s17)
- [18. 常见疑问](#s18)
- [19. 补充：继承（活动里遇到的）](#s19)

---

<a id="s1"></a>

## 1. 类是什么

**类 = 蓝图；对象 = 按蓝图造出来的东西。**

```cpp
class BankAccount {      // 蓝图
    ...
};

BankAccount a;           // 对象 1
BankAccount b;           // 对象 2
```

**类比：类 = 饼干模具，对象 = 压出来的饼干。**

**每个对象有自己的一份数据：**

```cpp
BankAccount a("Alice", 100);
BankAccount b("Bob", 50);
// 互不影响
```

---

<a id="s2"></a>

## 2. `.h` 和 `.cpp` 的分工

| 文件 | 放什么 | 类比 |
|---|---|---|
| `.h` | 类的**声明** | 菜单 |
| `.cpp` | 函数的**实现** | 厨房 |

```cpp
// bank.h
#pragma once
#include <string>

class BankAccount {
public:
    BankAccount();
    BankAccount(std::string owner, double balance);
    void deposit(double amount);
    double balance() const;

private:
    std::string owner_;
    double balance_;
};
```

```cpp
// bank.cpp
#include "bank.h"

BankAccount::BankAccount()
    : owner_(""), balance_(0.0) {}

BankAccount::BankAccount(std::string owner, double balance)
    : owner_(owner), balance_(balance) {}

void BankAccount::deposit(double amount) {
    balance_ += amount;
}

double BankAccount::balance() const {
    return balance_;          // ⚠️ 原文写成了 balacne_
}
```

**`BankAccount::` 的意思：这个函数属于 `BankAccount` 这个类。**

---

<a id="s3"></a>

## 3. `public` / `private`：封装

```cpp
class BankAccount {
public:
    void deposit(double amount);
    double balance() const;

private:
    std::string owner_;
    double balance_;
};
```

| 权限 | 谁能用 |
|---|---|
| `public` | 任何人 |
| `private` | 只有本类的成员函数 |

```cpp
BankAccount a("Alice", 100);

a.deposit(50);      // ✅
a.balance_;         // ❌ private
```

**为什么 private：** 所有修改必须走 `deposit`，类才能做检查。

---

<a id="s4"></a>

## 4. 构造函数与初始化列表

### 默认构造

```cpp
BankAccount::BankAccount()
    : owner_(""), balance_(0.0) {}
```

### 带参构造

```cpp
BankAccount::BankAccount(std::string owner, double balance)
    : owner_(owner), balance_(balance) {}
```

### 初始化列表 vs 函数体赋值

| 写法 | 时机 | 能初始化 const 成员 |
|---|---|---|
| `: x_(v)` | 出生时 | ✅ |
| 函数体 `x_ = v` | 出生后 | ❌ |

### 为什么成员加 `_`

```cpp
BankAccount(std::string owner) : owner_(owner) {}
//                          ↑参数   ↑成员
```

同名会冲突，成员加后缀 `_` 是常见约定。

---

<a id="s5"></a>

## 5. 析构函数

```cpp
class BankAccount {
public:
    ~BankAccount();      // ~ + 类名
};
```

| 类里有什么 | 需要析构 |
|---|---|
| `int` / `double` / `std::string` | ❌ |
| `new` 出来的指针 | ✅ 要 `delete` |
| 打开的文件句柄 | ✅ 要关闭 |

**你的 `Student` / `Book` 都不需要。**

---

<a id="s6"></a>

## 6. 完整例子：`BankAccount`

```cpp
// bank.h
#pragma once
#include <string>

class BankAccount {
public:
    BankAccount(std::string owner, double balance);
    void deposit(double amount);
    bool withdraw(double amount);
    double balance() const;
    std::string owner() const;

private:
    std::string owner_;
    double balance_;
};
```

```cpp
// bank.cpp
#include "bank.h"

BankAccount::BankAccount(std::string owner, double balance)
    : owner_(owner), balance_(balance) {}

void BankAccount::deposit(double amount) {
    if (amount > 0) balance_ += amount;
}

bool BankAccount::withdraw(double amount) {
    if (amount > balance_) return false;
    balance_ -= amount;
    return true;
}

double BankAccount::balance() const { return balance_; }
std::string BankAccount::owner() const { return owner_; }
```

```cpp
// main.cpp
int main() {
    BankAccount a("Alice", 100);
    a.deposit(50);
    std::cout << a.balance() << "\n";          // 150

    bool ok = a.withdraw(200);
    std::cout << ok << " " << a.balance() << "\n";   // 0 150
}
```

---

<a id="s7"></a>

## 7. 常见错误

| ❌ | 原因 | ✅ |
|---|---|---|
| `double balance_;` 放 public | 破坏封装 | 放 private |
| 构造函数体里给 const 成员赋值 | const 不能赋值 | 初始化列表 |
| `.cpp` 写 `BankAccount()` 没加类名 | 变成普通函数 | `BankAccount::BankAccount()` |
| 头文件没 `#pragma once` | 重复包含 | 加上 |
| 参数和成员同名 | 参数遮住成员 | `this->` 或改名 |

---

<a id="s8"></a>

## 8. 为什么需要 const

```cpp
long long countPeople(Planet earth);      // 看不出会不会改
long long countPeople(const Planet& earth);  // 编译器保证不改
```

| 没有 const | 有 const |
|---|---|
| 改没改只能读代码猜 | 编译器检查 |
| 运行时才发现 | **编译期报错** |

---

<a id="s9"></a>

## 9. const 成员函数

```cpp
class Planet {
public:
    long long population() const;    // 承诺不改对象
    void destroy();                  // 会改
private:
    long long people_;
};
```

```cpp
long long Planet::population() const {
    // people_ = 0;      // ❌
    return people_;      // ✅
}
```

**报错：**

```
cannot assign to non-static data member within const member function
```

### 原理：`this` 变 const

| 函数 | `this` 类型 |
|---|---|
| 非 const 成员函数 | `Planet* const this` |
| **const 成员函数** | **`const Planet* const this`** |

### 声明和定义都要写

```cpp
// .h
double balance() const;

// .cpp
double BankAccount::balance() const { ... }
```

少一个 → `out-of-line definition does not match any declaration`。

---

<a id="s10"></a>

## 10. const 对象

```cpp
const BankAccount a("Alice", 100);

a.balance();      // ✅ const 成员函数
a.deposit(50);    // ❌ 非 const 成员函数
```

**规则：const 对象只能调用 const 成员函数。**

**`deposit` 不能是 const，因为它要改 `balance_`。**

---

<a id="s11"></a>

## 11. const 成员变量

```cpp
class Circle {
public:
    Circle(double r) : radius_(r) {}
private:
    const double pi_ = 3.14159;    // ⚠️ 原文写成 Cirlce
    double radius_;
};
```

**const 成员必须在初始化列表里给值：**

```cpp
Circle(double r) : radius_(r) {}   // ✅
```

```cpp
Circle(double r) {
    radius_ = r;                   // ❌ 如果 radius_ 是 const
}
```

---

<a id="s12"></a>

## 12. const 指针

```cpp
const int* p1;              // 指向 const int
int* const p2 = &a;         // const 指针
const int* const p3 = &a;   // 都 const
```

| 写法 | 改内容 | 改指向 |
|---|---|---|
| `const int* p` | ❌ | ✅ |
| `int* const p` | ✅ | ❌ |
| `const int* const p` | ❌ | ❌ |

**口诀：`const` 在 `*` 左边锁内容，右边锁指针。**

---

<a id="s13"></a>

## 13. const 迭代器

```cpp
const std::vector<int>::iterator it = v.begin();   // const iterator
std::vector<int>::const_iterator cit = v.cbegin(); // const_iterator
```

| 写法 | 能 `++` | 能 `*it = 5` |
|---|---|---|
| `iterator` | ✅ | ✅ |
| `const_iterator` | ✅ | ❌ |
| `const iterator` | ❌ | ✅ |
| `const const_iterator` | ❌ | ❌ |

> **`const_iterator` 是"指向只读内容"；`const iterator` 是"迭代器本身不能动"。**

---

<a id="s14"></a>

## 14. const 与 auto

```cpp
const std::vector<int>& v = ...;

for (auto x : v) { }            // 复制，const 丢了
for (const auto& x : v) { }     // ✅ 不复制 + 只读

auto it = v.begin();            // 可改内容
const auto it2 = v.begin();     // 迭代器本身 const
```

---

<a id="s15"></a>

## 15. 设计原则

| 原则 | 说明 |
|---|---|
| 不改成员的函数加 `const` | 别人能在 const 对象上用 |
| 参数用 `const T&` | 不复制 + 能接收 const |
| 提供 const / 非 const 两个版本 | 如 `operator[]` |
| const 成员用初始化列表 | 唯一办法 |

```cpp
class Numbers {
public:
    int& operator[](size_t i) { return data_[i]; }
    const int& operator[](size_t i) const { return data_[i]; }
private:
    std::vector<int> data_;
};
```

---

<a id="s16"></a>

## 16. `#pragma once`

**问题：头文件被包含两次：**

```cpp
#include "student.h"
#include "student.h"
```

```
class Student { ... };
class Student { ... };   // ❌ redefinition
```

**解决：**

```cpp
#pragma once
```

**传统写法：**

```cpp
#ifndef STUDENT_H
#define STUDENT_H
...
#endif
```

**规则：所有 `.h` 第一行写 `#pragma once`；`.cpp` 不需要。**

---

<a id="s17"></a>

## 17. 完整例子：`Student`

```cpp
// student.h
#pragma once
#include <string>

class Student {
public:
    Student();
    Student(std::string name, int score);

    std::string name() const;
    int score() const;

    void setName(std::string name);
    void setScore(int score);

private:
    std::string name_;
    int score_;
};
```

```cpp
// student.cpp
#include "student.h"

Student::Student() : name_(""), score_(0) {}

Student::Student(std::string name, int score)
    : name_(name), score_(score) {}

std::string Student::name() const { return name_; }
int Student::score() const { return score_; }

void Student::setName(std::string name) { name_ = name; }
void Student::setScore(int score) { score_ = score; }
```

```cpp
// main.cpp
#include <iostream>
#include "student.h"

int main() {
    Student s("Alice", 100);
    std::cout << s.name() << " " << s.score() << "\n";   // Alice 100
    s.setScore(95);
    std::cout << s.score() << "\n";                       // 95
}
```

---

<a id="s18"></a>

## 18. 常见疑问

### Q1：private 了，main 怎么修改？

**通过 public setter。**

```cpp
void setScore(int s) { score_ = s; }   // 里面可以检查范围
```

### Q2：所有成员函数都 const，私有成员不就不能改？

**对，所以 setter 不能加 const。**

| 函数 | const |
|---|---|
| getter | ✅ |
| setter | ❌ |
| 查询/计算 | ✅ |

### Q3：同名参数遮住成员怎么办？

```cpp
void set(int capacity) {
    this->capacity = capacity;   // ✅
    // 或参数改名 newCapacity
}
```

---

<a id="s19"></a>

## 19. 补充：继承（活动里遇到的）

```cpp
// vehicle.h
#pragma once

class Vehicle {
public:
    Vehicle(int capacity);
    int getCapacity();
    void setCapacity(int capacity);

private:
    int capacity;
    int passengers;
};
```

```cpp
// elevator.h
#pragma once
#include "vehicle.h"

class Elevator : public Vehicle {      // ✅ public 继承
public:
    Elevator(int capacity, int floor);
    int getFloor();

private:
    int floor_;
};
```

```cpp
// elevator.cpp
#include "elevator.h"

Elevator::Elevator(int capacity, int newFloor)
    : Vehicle(capacity),      // ① 先构造父类部分
      floor_(newFloor) {}     // ② 再构造自己的成员

int Elevator::getFloor() { return floor_; }
```

**要点：**

| 点 | 说明 |
|---|---|
| `: public Vehicle` | 只有 public 继承，外部才能调 `getCapacity()` |
| `Vehicle(capacity)` | 在初始化列表里**调用父类构造**，不能写 `Vehicle.capacity(...)` |
| 不能直接改父类 private 成员 | 只能通过父类构造函数/方法 |

**构造顺序：**

```
① 父类 Vehicle(capacity)
② 自己的成员 floor_
③ 构造函数体
```

**输出：**

```
seats 8, on floor 3
```

---

## 一句话总结

> **`const` = 承诺不改。**
> **类 = 数据私有 + 公开接口。**
> **继承 = 先请父类出场，再安排自己。**
