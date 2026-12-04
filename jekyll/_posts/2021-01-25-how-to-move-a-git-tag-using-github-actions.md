---
layout: post
title: "How to move a git tag using GitHub Actions"
date: 2021-01-25
lang: en
tags: ["Git", "Github Actions", "Github", "Automation"]
excerpt: "Sometimes you may want to move or advance a tag as part of your GitHub Actions pipeline."
description: "Advance or move a git tag using console and GitHub Actions"
image: "/img/medium/how-to-move-a-git-tag-using-github-actions/cover.jpg"
---

<figure class="post-figure">
  <img class="post-image" src="/img/medium/how-to-move-a-git-tag-using-github-actions/cover.jpg" alt="">
  <figcaption>Image by <a href="https://pixabay.com/ru/users/prettysleepy-2973588/?utm_source=link-attribution&amp;utm_medium=referral&amp;utm_campaign=image&amp;utm_content=3887038">Prettysleepy</a> from <a href="https://pixabay.com/ru/?utm_source=link-attribution&amp;utm_medium=referral&amp;utm_campaign=image&amp;utm_content=3887038">Pixabay</a></figcaption>
</figure>

Sometimes you may want to move or advance a tag as part of your GitHub Actions pipeline.

First, make sure you know what you’re doing — **moving tags in a git repository is generally a bad idea**, since it may mess with other people’s repositories and incur non-reproducible build and deployment issues. However, there are some workflows and cases that justify moving tags.

For instance, you may have a `latest`, or a `nightly` tag in your repository, which you use to execute a nightly build.

If you want to manually move a tag using your local development environment, this would be as simple as:

```
# delete the tag both locally and in the origin remote
git tag -d nightly
git push origin :nightly
```

```
# recreate the tag at the new location
git tag nightly
git push origin nightly
```

But manual work is no fun. Let’s try to automate it using [GitHub Actions](https://github.com/features/actions).

First, we’re going to create a new `advance-nightly-tag.yaml` file and put it into our `.github/workflows` folder. For testing purposes, let’s just trigger it on push:

```
name: "advance nightly tag"
on:
    push:
jobs:
    advanceNightlyTag:
      runs-on: ubuntu-latest
```

There will be a single step using the `actions/github-script` action:

{% raw %}
```
steps:
- name: Advance nightly tag
  uses: actions/github-script@v3
  with:
    github-token: ${{secrets.GITHUB_TOKEN}}          
    script: |
```
{% endraw %}

Inside the `script` section, we may basically write any JavaScript code. We’re going to use [oktokit/rest.js](https://octokit.github.io/rest.js/) which is made available inside this script under by `github-script`, under the variable name `github`. It allows us to call into GitHub API using JavaScript. Here’s a call that would remove a `nightly` tag:

```
github.git.deleteRef({
  owner: context.repo.owner,
  repo: context.repo.repo,
  ref: "tags/nightly"
})
```

And here’s a call that would create it anew, note the `context.sha` parameter that points to the current commit:

```
github.git.createRef({
  owner: context.repo.owner,
  repo: context.repo.repo,
  ref: "refs/tags/nightly",
  sha: context.sha
})
```

We could have just ran those two calls one after another, and it would most likely work. However, we’re going to make our code a little bit more resilient:

- **these calls to the API are asynchronous**, which means that the first call might be executed on the server before the second, and the script will fail. We’ll add the `await` keyword before each call, so that the second call only executes once the first one is finished;
- the first call will fail if the tag is initially not present, so we’ll wrap it into`try-catch` and provide a meaningful warning message.

So here’s the full code of our `advance-nightly-tag.yaml` file:

{% raw %}
```
name: "advance nightly tag"
on:
    push:
jobs:
    advanceNightlyTag:
      runs-on: ubuntu-latest
      steps:
      - name: Advance nightly tag
        uses: actions/github-script@v3
        with:
          github-token: ${{secrets.GITHUB_TOKEN}}          
          script: |
            try {
                await github.git.deleteRef({
                  owner: context.repo.owner,
                  repo: context.repo.repo,
                  ref: "tags/nightly"
                })
            } catch (e) {
              console.log("The nightly tag doesn't exist yet: " + e)
            }
            await github.git.createRef({
              owner: context.repo.owner,
              repo: context.repo.repo,
              ref: "refs/tags/nightly",
              sha: context.sha
            })
```
{% endraw %}

A sample project with this GitHub Action [is available at GitHub](https://github.com/forketyfork/test-actions).
