---
layout: post
date: 2012-04-10
lang: en
title: "Ext JS 4: How to wrap text in grid headers or cells"
tags: ["css", "extjs", "extjs 4", "grid", "sencha", "wrap"]
---

Here's a CSS hack for ExtJS 4 to wrap the text in grid columns for all grids in the application:

```css
.x-column-header-inner .x-column-header-text {
    white-space: normal;
}

.x-column-header-inner {
    line-height: normal;
    padding-top: 3px !important;
    padding-bottom: 3px !important;
    text-align: center;
    top: 20%;
}
```

And here's the trick to make it work for a single grid. You should configure your grid with an id:

```javascript
{
    xtype   : 'grid',
    id      : 'somegrid',
    ...
}
```

And add this id to the CSS path:

```css
#somegrid .x-column-header-inner .x-column-header-text {
    white-space: normal;
}

#somegrid .x-column-header-inner {
    line-height: normal;
    padding-top: 3px !important;
    padding-bottom: 3px !important;
    text-align: center;
    top: 20%;
}
```

Here's a hack to wrap text in grid cells:

```css
.x-grid-cell-inner {
    white-space: normal
}
```

And that's the same hack for a single grid:

```css
#somegrid .x-grid-cell-inner {
    white-space: normal
}
```
