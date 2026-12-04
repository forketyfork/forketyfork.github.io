---
layout: post
title: "Custom String Comparison in Java"
date: 2021-05-13
lang: en
tags: ["Java", "Programming", "Sorting"]
excerpt: "A hidden gem in the standard Java library is the <a href=\"https://docs.oracle.com/en/java/javase/16/docs/api/java.base/java/text/RuleBasedCollator.html\">RuleBasedCollator</a> class. It allows you to define custom <strong>collation — a set of rules for comparison between different characters in a string — </strong>in a flexible way. Your use cases might be one of the following:"
description: "Custom String Comparison in Java A hidden gem in the standard Java library is the RuleBasedCollator class. It allows you to define custom collation — a set of rules for comparison between different …"
image: "/img/medium/custom-string-comparison-in-java/cover.jpg"
---

<figure class="post-figure">
  <img class="post-image" src="/img/medium/custom-string-comparison-in-java/cover.jpg" alt="">
  <figcaption>Image by <a href="https://pixabay.com/ru/users/analogicus-8164369/?utm_source=link-attribution&amp;utm_medium=referral&amp;utm_campaign=image&amp;utm_content=3314992">analogicus</a> from <a href="https://pixabay.com/ru/?utm_source=link-attribution&amp;utm_medium=referral&amp;utm_campaign=image&amp;utm_content=3314992">Pixabay</a></figcaption>
</figure>

A hidden gem in the standard Java library is the [RuleBasedCollator](https://docs.oracle.com/en/java/javase/16/docs/api/java.base/java/text/RuleBasedCollator.html) class. It allows you to define custom **collation — a set of rules for comparison between different characters in a string —** in a flexible way. Your use cases might be one of the following:

- you need to sort strings with uppercase characters with higher or lower priority than lowercase characters;
- you want to set higher or lower precedence for characters with an accent (like à) or any other non-Latin characters;
- you need to specify any other non-standard rules for character precedence that would be too complicated to define in a `Comparator` implementation.

The `RuleBasedCollator` class allows you to set the rules in a convenient and flexible manner, just by writing them as a string expression. For instance, if you sort the following list in a usual order, you get the expected result (I’m using the `Stream.toList()` method from Java 16 here — in earlier versions of Java you can just use `.collect(Collectors.toList())`):

```java
var strings = List.of("aaa", "bbb", "ddd", "ccc", "aba");

var sortedStrings = strings.stream().sorted().toList();

System.out.println(sortedStrings);

// => [aaa, aba, bbb, ccc, ddd]
```

If you now want letter `b` to rank higher than letter `a` but keep all the other comparison rules the same, you could write such rule as follows: `< b < a`. Here it is in practice:

```java
var collator = new RuleBasedCollator("< b < a");

var strings = List.of("aaa", "bbb", "ccc", "aba");

var sortedStrings = strings.stream()
                .sorted(collator::compare)
                .toList();

System.out.println(sortedStrings);

// => [bbb, aba, aaa, ccc, ddd]
```

There are more complicated examples of usage of the `RuleBasedCollator` class in the [JavaDocs](https://docs.oracle.com/en/java/javase/16/docs/api/java.base/java/text/RuleBasedCollator.html)— check them out to know more.
