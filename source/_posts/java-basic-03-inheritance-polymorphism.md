---
title: Java 基础 03 · 继承与多态（抽象类 / 接口 / final / 枚举）
date: 2026-12-23 21:09:00
tags: [Java, 期末复习]
categories: [课程与考试, 期末复习]
---

这是 Java 基础第三讲笔记：继承与方法重写、抽象类、接口、final 关键字、枚举的用法与区别。

<!-- more -->


> Day 3 笔记。配套练习：`Animal` / `Dog` / `Cat`、`Flyable` / `Bird`、`Main`。
> 主线：继承（extends）→ 重写（@Override）→ 多态（父类引用指子类对象）→ 抽象类 / 接口 → final / enum。

## 目录

- [1. 写法 extends](#1-写法-extends)
- [2. 方法重写](#2-方法重写)
- [3. 多态](#3-多态)
- [4. 继承中的访问权限](#4-继承中的访问权限)
- [5. 所有类都继承 Object](#5-所有类都继承-object)
- [6. 抽象类](#6-抽象类)
- [7. 接口 interface](#7-接口-interface)
- [8. 抽象类 vs 接口](#8-抽象类-vs-接口)
- [9. final](#9-final)
- [10. 枚举 enum](#10-枚举-enum)
- [11. 易错点](#11-易错点)

---

## 1. 写法 extends

C++ 是 `class Dog : public Animal`，Java 换成 `extends`：

```java
public class Animal {
    protected String name;          // protected：子类可以直接用

    public Animal(String name) {
        this.name = name;
    }

    public void speak() {
        System.out.println(name + "发出声音");
    }
}

public class Dog extends Animal {          // Dog 继承 Animal
    public Dog(String name) {
        super(name);                       // 调用父类构造器，必须写在第一行
    }

    @Override
    public void speak() {                  // 重写父类方法
        System.out.println(name + "汪汪");
    }
}
```

三个要点：

- **`super(...)` 必须写在子类构造器的第一行**。不写的话编译器会自动插入无参 `super()`（前提是父类有无参构造器；父类只有带参构造器就会编译报错）
- **`super.方法()`** 可以在子类里调用父类的原方法，比如 `super.speak();`
- Java 的类**只能继承一个父类**（单继承），C++ 的多继承在 Java 里用接口解决

## 2. 方法重写

子类和父类有一模一样的方法（名字、参数、返回值都相同），就叫**重写**。此时调子类对象会走子类版本。`@Override` 可写可不写，建议写：名字写错时编译器会报错。

| 对比 | 重载 Overload | 重写 Override |
|---|---|---|
| 在哪里 | 同一个类里 | 子类重写父类 |
| 方法名 | 相同 | 相同 |
| 参数列表 | 必须不同 | 必须相同 |
| 什么时候决定 | 编译时 | 运行时（多态） |

## 3. 多态

```java
Animal a = new Dog("旺财");   // 变量是 Animal 类型，对象是 Dog
a.speak();                    // 旺财 汪汪 ← 调用的是 Dog 的 speak
```

**调用哪个方法，看的是 `new` 后面的真实类型，不是变量的声明类型** —— 这就是多态。

最大的好处：一个数组装不同的子类。

```java
Animal[] zoo = { new Dog("旺财"), new Cat("咪咪"), new Dog("小黄") };
for (Animal x : zoo) {
    x.speak();                // 每个对象自己喊自己的
}
```

### 必记规则

**变量能调哪些方法，看声明类型；实际执行哪个实现，看 new 出来的运行类型。**

```java
Flyable f = new Bird("小鸟");
f.fly();                      // ✅ Flyable 里有 fly
f.speak();                    // ❌ 编译错误：Flyable 接口里没有 speak

Bird b = new Bird("小鸟");
b.speak();                    // ✅ 子类对象什么都能调
b.fly();                      // ✅
```

## 4. 继承中的访问权限

| 父类成员修饰符 | 子类能不能直接用 |
|---|---|
| `private` | ❌ 不能（要通过父类的 getter） |
| 不写（默认） | ✅ 同包可以 |
| `protected` | ✅ 可以 |
| `public` | ✅ 可以 |

## 5. 所有类都继承 Object

Java 里所有类，即使不写 `extends`，默认都继承 `Object`。所以每个对象都有 `toString()`、`equals()`、`hashCode()` —— Day 2 重写 `toString()` 其实就是在重写 `Object` 的方法。

## 6. 抽象类

“动物”本身没有具体叫声。如果希望**父类只规定“必须有 speak”，具体说什么交给子类**，就把方法写成抽象的：

```java
public abstract class Animal {              // 类也要加 abstract
    protected String name;

    public Animal(String name) {
        this.name = name;
    }

    public abstract void speak();           // 没有方法体，分号结尾
}
```

- 抽象类**不能 `new`**：`new Animal("x")` 直接编译报错
- 子类**要么重写所有抽象方法，要么自己也声明 abstract**
- 抽象类可以有普通字段、普通方法、构造器

```java
public class Dog extends Animal {
    public Dog(String name) { super(name); }

    @Override
    public void speak() {
        System.out.println(name + "汪汪");
    }
}
```

## 7. 接口 interface

接口是一份**能力清单**。Java 只能继承一个父类，但**可以实现多个接口**：

```java
public interface Flyable {
    void fly();                // 接口里默认是 public abstract，不写方法体
}

public class Bird extends Animal implements Flyable {
    public Bird(String name) { super(name); }

    @Override
    public void speak() {
        System.out.println(name + "叽叽");
    }

    @Override
    public void fly() {
        System.out.println(name + "在飞");
    }
}
```

- 用 `implements` 实现接口，**接口里所有方法都要实现**
- 可以写 `implements Flyable, Swimmable`（多个接口用逗号隔开）
- 接口也能用来做多态：`Flyable f = new Bird("小鸟"); f.fly();`

## 8. 抽象类 vs 接口

| | 抽象类 abstract class | 接口 interface |
|---|---|---|
| 关系 | “**是什么**”（狗是动物） | “**能做什么**”（鸟能飞） |
| 字段 | ✅ 可以 | 一般只放常量 |
| 构造器 | ✅ 有 | ❌ 没有 |
| 普通方法（有方法体） | ✅ 可以 | ❌ 一般没有（Java 8+ 的 default 先不管） |
| 子类数量 | 只能 `extends` 1 个 | 可以 `implements` 多个 |

## 9. final

1. `final` **变量**：只能赋值一次，类似 `const`
2. `final` **方法**：子类不能重写
3. `final` **类**：不能被继承（`String` 就是 `final` 的）

```java
final int MAX = 100;
MAX = 200;                     // ❌ 报错

final StringBuilder sb = new StringBuilder("a");
sb.append("b");                // ✅ 可以：对象内部内容能变
sb = new StringBuilder();      // ❌ 报错：不能再指向别的对象
```

## 10. 枚举 enum

```java
public enum Color { RED, GREEN, BLUE }

Color c = Color.RED;
switch (c) {
    case RED:   System.out.println("红"); break;
    case GREEN: System.out.println("绿"); break;
}
```

## 11. 易错点（练习里踩过的）

| 错误 | 正确做法 |
|---|---|
| 一个 `.java` 文件里写多个 `public class` | 一个文件一个 public 类，类名 = 文件名 |
| `public static void Main(String[] args)` | 入口方法名必须全小写 `main` |
| `public abstract void speak(){};` | 抽象方法没有方法体：`public abstract void speak();` |
| 父类 `private` 字段，子类直接 `name` | 改成 `protected`，或加 `getName()` |
| `Flyable f = new Bird(); f.speak();` | 接口变量只能调接口里有的方法 |
| `super(...)` 不在构造器第一行 | 必须第一行 |
| 重写方法不写 `@Override` | 建议写，名字写错能被发现 |
