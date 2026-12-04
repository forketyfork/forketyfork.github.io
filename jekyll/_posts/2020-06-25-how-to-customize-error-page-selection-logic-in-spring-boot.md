---
layout: post
title: "How to customize error page selection logic in Spring Boot"
date: 2020-06-25
lang: en
tags: ["Spring Boot", "Error Handling", "Custom Error Page"]
excerpt: "Spring Boot provides a comprehensive error handling for web applications and REST services using its <code>BasicErrorController</code>. This class has an important extension point —<a href=\"https://docs.spring.io/spring-boot/docs/current/api/org/springframework/boot/autoconfigure/web/servlet/error/ErrorViewResolver.html\"> <code>ErrorViewResolver</code></a> that allows us to customize the logic of selecting pages for different errors."
description: "Customizing error pages for Spring Boot based web application"
image: "/img/medium/how-to-customize-error-page-selection-logic-in-spring-boot/cover.jpg"
---

<figure class="post-figure">
  <img class="post-image" src="/img/medium/how-to-customize-error-page-selection-logic-in-spring-boot/cover.jpg" alt="">
  <figcaption>Image by <a href="https://pixabay.com/users/2396521-2396521/?utm_source=link-attribution&amp;utm_medium=referral&amp;utm_campaign=image&amp;utm_content=2013066">2396521</a> from <a href="https://pixabay.com/?utm_source=link-attribution&amp;utm_medium=referral&amp;utm_campaign=image&amp;utm_content=2013066">Pixabay</a></figcaption>
</figure>

Spring Boot provides a comprehensive error handling for web applications and REST services using its `BasicErrorController`. This class has an important extension point —[ `ErrorViewResolver`](https://docs.spring.io/spring-boot/docs/current/api/org/springframework/boot/autoconfigure/web/servlet/error/ErrorViewResolver.html) that allows us to customize the logic of selecting pages for different errors.

In a simple case, if you want to change how the “Whitelabel Error Page” looks like, you can simply create a custom page and put it into a conventional location. E.g. to handle error 404, just put a page named `404.html` into `resources/public/error` folder of your project.

But this may not be enough if your pages are located in a different place or if you want to customize the logic used to select them for a particular error.

Suppose we have the following controller with a `/goodpage` and a `/badpage` that for some reason produces an error. We can use the bad page to simulate the server-side error:

```
@Controller
public class MyController {

    @GetMapping("/goodpage")
    public String goodpage() {
        return "good";
    }

    @GetMapping("/badpage")
    public String badpage() {
        throw new RuntimeException("Bad!");
    }

}
```

Now we want to show a special view located at `resources/public/mycustomfolder/oops.html` every time a nasty server-side 5xx error happens and keep the default behavior for all other errors. Here’s how the `/resources` folder layout would look like:

<figure class="post-figure">
  <img class="post-image" src="/img/medium/how-to-customize-error-page-selection-logic-in-spring-boot/figure-02.png" alt="">
</figure>

To achieve this, we’ll need the following `ErrorViewResolver` configuration:

```
@Configuration
public class ErrorPageConfig {

    @Bean
    public ErrorViewResolver errorViewResolver(
            ApplicationContext applicationContext,
            ResourceProperties resourceProperties) {

        return new DefaultErrorViewResolver(
                applicationContext,
                resourceProperties) {
```

```
            @Override
            public ModelAndView resolveErrorView(
                    HttpServletRequest request,
                    HttpStatus status,
                    Map<String, Object> model) {

                if (status.is5xxServerError()) {
                    return new ModelAndView("mycustomfolder/oops");
                }
                return super.resolveErrorView(request, status, 
                    model);
            }
```

```
        };
    }

}
```

This configuration selects the page `/mycustomfolder/oops.html` for every 5xx error and uses the default Spring Boot behavior for all other cases.

To make sure we can address the page by its name without extension, use the following configuration in `application.yml` :

```
spring:
  mvc:
    view:
      suffix: .html
```
