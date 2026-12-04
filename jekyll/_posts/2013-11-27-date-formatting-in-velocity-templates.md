---
layout: post
date: 2013-11-27
lang: en
title: "Date formatting in Velocity templates"
tags: ["date", "format", "template", "velocity"]
---

Here's how to format a date inside a velocity template. Add an additional velocity-tools library in your dependencies:

```xml
<dependency>
     <groupId>org.apache.velocity</groupId>
     <artifactId>velocity-tools</artifactId>
     <version>2.0</version>
</dependency> 
```

Import the [DateTool](http://velocity.apache.org/tools/devel/javadoc/org/apache/velocity/tools/generic/DateTool.html) class:

```java
import org.apache.velocity.tools.generic.DateTool;
```

Add an instance of this class to the VelocityContext:

```java
VelocityContext context = new VelocityContext();
context.put("date", new DateTool());
```

Add your date object to the context:

```java
context.put("some_date", new Date());
```

Use the DateTool parameter in the template to format date:

```java
$date.format('dd.MM.yyyy', $some_date)
```
