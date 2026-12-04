---
layout: post
title: "Helm’s Horrible Hyphens of Hell"
date: 2023-07-28
lang: en
tags: ["Helm", "Kubernetes", "Best Practices"]
excerpt: "Honestly, I think that Helm is a terrible templating tool if you use it for anything complicated. One of the worst things in Helm charts looks like this: <code>{{-</code> and <code>-}}</code>."
description: "Helm’s Horrible Hyphens of Hell Honestly, I think that Helm is a terrible templating tool if you use it for anything complicated. One of the worst things in Helm charts looks like this: {{- and …"
image: "/img/medium/helms-horrible-hyphens-of-hell/cover.jpg"
---

<figure class="post-figure">
  <img class="post-image" src="/img/medium/helms-horrible-hyphens-of-hell/cover.jpg" alt="">
  <figcaption>Image by <a href="https://pixabay.com/de/users/christoph-47781/?utm_source=link-attribution&amp;utm_medium=referral&amp;utm_campaign=image&amp;utm_content=171653">Chris</a> from <a href="https://pixabay.com/de//?utm_source=link-attribution&amp;utm_medium=referral&amp;utm_campaign=image&amp;utm_content=171653">Pixabay</a></figcaption>
</figure>

{% raw %}
Honestly, I think that Helm is a terrible templating tool if you use it for anything complicated. One of the worst things in Helm charts looks like this: `{{-` and `-}}`.
{% endraw %}

Helm uses the Go templating engine. If you see a minus (hyphen) sign after the opening brackets, this means that the engine will “chomp” all the whitespace before the brackets, **including a newline**. If a hyphen appears before the closing brackets, all the whitespace after the brackets will get chomped too.

Let’s look at a simple example. If you place this snippet anywhere inside your Helm templates, both those expressions will turn into completely valid single-line comments:

{% raw %}
```go
# {{ "Hello," }}
{{- " world" }}

# {{ "Hello, " -}}
{{ "world" }}
```
{% endraw %}

{% raw %}
In the first case, `{{-` at the beginning of the second expression will chomp the preceding newline and join the strings.
{% endraw %}

In the second case, `-}}` at the end of the first expression will chomp the following newline and join the strings.

```go
# Hello, world

# Hello, world
```

Using hyphens is described as one of the “best practices” of formatting in the [official documentation](https://helm.sh/docs/chart_best_practices/templates/#formatting-templates):

> Templates should chomp whitespace where possible:

{% raw %}
```go
foo:
  {{- range .Values.items }}
  {{ . }}
  {{ end -}}
```
{% endraw %}

**Please, don’t follow this best practice blindly.** Usually, the point of removing whitespace is to avoid having empty lines in the generated file. **But empty lines are not as problematic as accidentally clumping together two different lines**, which renders the whole template invalid.

Here’s an example of a section where we define environment variables for the Deployment. Based on some flag in `values.yaml`, we need to define either variable `VAR1` or variable `VAR2`.

Try to find an issue with this simple snippet of code just by looking at it:

{% raw %}
```go
env:
  {{- if .Values.myFlag -}}
  - name: "VAR1"
    value: "value1"
  {{- else -}}
  - name: "VAR2"
    value: "value2"
  {{- end -}}
image: "ubuntu"
```
{% endraw %}

Here’s the absolute mess it renders to. Rightfully so, because we’ve “chomped” the newline after `env` and before `image`:

```go
env:- name: "VAR1"
    value: "value1"image: "ubuntu"
```

We could easily fix this by removing the opening hyphen for `if` and the closing hyphen after `end`:

{% raw %}
```go
env:
  {{ if .Values.myFlag -}}
  - name: "VAR1"
    value: "value1"
  {{- else -}}
  - name: "VAR2"
    value: "value2"
  {{- end }}
image: "ubuntu"
```
{% endraw %}

However, the real problem is, **it’s very easy to make such a mistake, and it’s completely unclear how to consistently write Helm code to avoid it.**

It’s not so bad when the error simply leads to yaml syntax failure, and the template just doesn’t get applied. **But it’s not always so.** Sometimes the yaml is completely correct, **but it doesn’t work as you would expect. And that can cost you hours of investigation.**

The takeaway: don’t use those **hyphens of hell** as a rule of thumb just to avoid newlines. Use them only if you absolutely need to.
