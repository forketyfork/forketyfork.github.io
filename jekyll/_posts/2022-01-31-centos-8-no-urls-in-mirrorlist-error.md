---
layout: post
title: "CentOS 8: No URLs in mirrorlist error"
date: 2022-01-31
lang: en
tags: ["Centos", "Centos 8", "Package Manager", "Linux", "Docker"]
excerpt: "If you use CentOS 8, you might have noticed that starting from January 31, 2022, installing packges with <code>yum</code> no longer works with an error <code>No URLs in mirrorlist</code>, similar to the following:"
description: "CentOS 8: No URLs in mirrorlist error If you use CentOS 8, you might have noticed that starting from January 31, 2022, installing packges with yum no longer works with an error No URLs in mirrorlist …"
image: "/img/medium/centos-8-no-urls-in-mirrorlist-error/cover.jpg"
---

<figure class="post-figure">
  <img class="post-image" src="/img/medium/centos-8-no-urls-in-mirrorlist-error/cover.jpg" alt="">
</figure>

If you use CentOS 8, you might have noticed that starting from January 31, 2022, installing packges with `yum` no longer works with an error `No URLs in mirrorlist`, similar to the following:

```
Error: Failed to download metadata for repo 'appstream': Cannot prepare internal mirrorlist: No URLs in mirrorlist
```

**The same issue could hit you if you use Docker container images based on `centos:8`**

What is the reason behind this? Why did everything work fine just yesterday? This short article explains the reason of the error and how to solve it.

On January 31, 2022, CentOS team has finally [removed](https://www.centos.org/centos-linux-eol/) all packages for CentOS 8 from the official mirrors. **CentOS 8 has reached its end-of-life on December 31, 2021**, but the packages were kept on the official mirrors for a while. Now they’re moved to [https://vault.centos.org](https://vault.centos.org)

The proper way of handling the issue would be to migrate to CentOS Stream 8. **But what if you can’t afford this?** Here’s a solution that worked for me.

If you still need to run your old CentOS 8, you can update the repos in `/etc/yum.repos.d` to use `vault.centos.org` instead of `mirror.centos.org` . Here are two simple commands to do this, both need to be run with `sudo`:

```bash
sudo sed -i -e "s|mirrorlist=|#mirrorlist=|g" /etc/yum.repos.d/CentOS-*
sudo sed -i -e "s|#baseurl=http://mirror.centos.org|baseurl=http://vault.centos.org|g" /etc/yum.repos.d/CentOS-*
```

They essentially replace the base URL with the one that’s still functioning. This should solve the issue for a while, but keep in mind that you **won’t receive any updates for CentOS 8** anymore. In the long run, try to upgrade to the Stream version.

This solution worked for me. I hope this short article helped to resolve the issue for you too.

**Update:** if you face an **“Error setting up base repository”** error during CentOS 8 installation, it’s related to the same problem, and can be fixed as described [in my follow-up article](/blog/2022/02/02/centos-8-installation-error-setting-up-base-repository/).
