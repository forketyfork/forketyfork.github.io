---
layout: post
title: "Generative UI vs. Opinionated UI for Code Review"
date: 2026-12-17
tags: [AI, Code Review, UX]
image: /img/generative-ui-vs-opinionated-ui/cover.jpg
---

<p>Generative UI has one serious flaw: users tend to get used to a specific UI and don't like when it morphs right under their fingers so that they need to find their way around it afresh every time.</p>

<figure class="post-figure">
  <img class="post-image" src="{{ '/img/generative-ui-vs-opinionated-ui/cover.jpg' | relative_url }}" alt="Sunlight crossing the repeating rails of a concrete spiral staircase" width="1440" height="936" decoding="async">
  <figcaption>Photo by <a href="https://unsplash.com/photos/a-spiral-staircase-in-a-concrete-building-Se7dq0EK5E8">Clay Banks on Unsplash</a>.</figcaption>
</figure>

<p>But opinionated UI is so limiting, I hear you say. Let the agent decide what it wants to show and how, let's give it a freeform canvas to present the user with interactive components, and let everyone build their own UI! Each team, each person has their own code review tool.</p>

<p>I believe there was a shorter name for the "opinionated UI", and it's... "UI". Yes, that UI we all got used to for the past decades, where you have just one interface of an application with some controlled configurability, like themes and font configuration. It's not ideal, but it has merit.</p>

<p>Generative UI is great for one-off experiments and prototyping. <strong>But stable user flows require stable UI:</strong> our muscle memory knows where to look, we don't get lost in each other's working environments and screenshots, we have support and quality assurance from the developers of this UI.</p>

<p>Code review is one of such flows: I don’t want an agent redesigning my code review UI every time I open a PR. I don't want it to generate a canvas with diffs, diagrams and grouped changes which is different every time.</p>

<p>If I review code every day in the same UI, I know where to find the next changed file, how to expand a diff, and where to ask a question about a line. I don’t want to spend the first minute of every review figuring out where those controls went this time. I don't want to spend hours making my way around other teams' generative UIs that they've built for the same reason.</p>

<p>I’d give the agent stable review API and let it compose the walkthrough around the existing structure and components. The product owns the diff, navigation, structure, and "ask about this" functionality. <strong>The agent decides what’s worth explaining about this specific change.</strong></p>

<hr>

<p><small>Originally published on <a href="https://lnkd.in/p/dMacpZYh">LinkedIn</a>.</small></p>
