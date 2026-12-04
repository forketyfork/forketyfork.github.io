---
layout: post
date: 2015-02-06
lang: en
title: "Solving issues with installing the \"Real World OCaml\" prerequisite libraries under Mac OS X"
tags: ["async_graphics", "cohttp", "mac os x", "ocaml", "yosemite"]
---

I’ve run into some troubles installing the «Real World Ocaml» prerequisites under Mac OS X Yosemite. The installation process is described on the books’ wiki [here](https://github.com/realworldocaml/book/wiki/Installation-Instructions). I've found little help by googling the error messages, which possibly means they could be very specific to my installation. So I've decided to share my experience in case someone runs into similar issues.<br>
    At one point, the instruction advises you to install some libraries that are used throughout the book, by issuing the following command:

```bash
opam install \
   async yojson core_extended core_bench \
   cohttp async_graphics cryptokit menhir
```

At first I’ve failed to install the cohttp and async\_graphics packages. Possibly that was because I already had objective-caml installed, and my process of installation deviated a bit from the one prescribed by the instruction.<br>
    The cohttp package depends on ctypes package, which was failing with the following error:

```bash
# fatal error: 'ffi.h' file not found
# #include <ffi.h>
```

To solve it, just install libffi and add it to LDFLAGS environment variable for the time of build:

```bash
brew install libffi
export LDFLAGS=-L/usr/local/opt/libffi/lib
opam install cohttp
```

If during the installation of async\_graphics module you receive an error:

```bash
# Error: Unbound module Graphics
```

That probably means you’ve installed objective-caml without the Graphics module, which may be verified by the listing:

```bash
ls /usr/local/opt/objective-caml/lib/ocaml/graphics*
```

If the listing is empty, then you should reinstall objective-caml with graphics:

```bash
brew uninstall objective-caml
brew install objective-caml --with-x11
```

Now the process of installing the async\_graphics package should work just fine:

```bash
opam install async_graphics
```
