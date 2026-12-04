---
layout: post
date: 2014-01-31
lang: en
title: "Creating the simplest HTTP server with basic authentication using node.js"
tags: ["authentication", "basic", "http", "node.js"]
---

In this article I will show you how to create the simplest possible HTTP server with basic authentication in node.js. I have to warn you though, I needed a quick and dirty solution for testing purposes, so this is definitely not for production use. You should at least keep hashes of user passwords, not plaintext passwords themselves, and use digest authentication as a more secure method.<br>
        First, install the htpasswd module globally:

```bash
npm install -g htpasswd
```

Create a directory for your project and install http-auth module locally:

```bash
npm install http-auth
```

Create a file auth-server.js with your editor of choice. Put the following lines into it:

```javascript
var http = require("http");
var auth = require("http-auth");

var basic = auth.basic({
    file: __dirname + '/htpasswd'
});

http.createServer(basic, function(req, res) {
    console.log('Received request: ' + req.url);
    res.end('User successfully authenticated: ' + req.user);
}).listen(8080);
```

Now create a file htpasswd in the same directory and populate it with a user name and a password separated by a colon:

```bash
forketyfork:mypassword
```

Now run the node server:

```bash
node auth-server.js
```

Go to the [http://localhost:8080](http://localhost:8080/) URL in your browser. It will greet you with a standard basic-auth panel to enter your username and password. After successful authentication, you will see the message from server.<br>
        For more info on how to use the http-auth package for basic and digest authentication, see its page on github: [https://github.com/gevorg/http-auth](https://github.com/gevorg/http-auth). For more info on htpasswd module, including using different types of hashes instead of plain text passwords, see [https://github.com/gevorg/htpasswd](https://github.com/gevorg/htpasswd).
