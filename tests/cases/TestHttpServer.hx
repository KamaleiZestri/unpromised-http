package cases;

import haxe.Resource;
import haxe.io.Bytes;
import http.HttpClient;
import http.HttpError;
import http.server.HttpServer;
import utest.Assert;
import utest.Async;
import utest.Test;

@:timeout(20000)
class TestHttpServer extends Test {
    var port:Int = 9876;
    var httpServer:HttpServer;

    private var protocol = "http";
    private var secure:Bool = false;
	public function new(secure:Bool = false) {
        super();
        this.secure = secure;
        protocol = (this.secure) ? "https" : "http";
    }

    function setupClass() {
        httpServer = new HttpServer({
            secure: this.secure,
            sslPrivateKey: Resource.getString("private.key"),
            sslCertificate: Resource.getString("certificate.crt"),
            sslPrivateKeyPassword: "changeit",
            sslAllowSelfSignedCertificates: true
        });
        httpServer.start(port);
    }

    function teardownClass() {
        httpServer.stop();
    }

    function testBasic(async:Async) {
        httpServer.onRequest = (httpRequest, httpResponse) -> {
            Assert.equals("/foo/bar", httpRequest.url.path);
            Assert.equals("GET", httpRequest.method);
            httpResponse.write("this is the response");
            return Success(httpResponse);
        };

        var client = new HttpClient();
        switch (client.get('${protocol}://localhost:${port}/foo/bar')) 
        {
            case Success(response):
                Assert.equals("this is the response", response.bodyAsString);
                async.done();
            case Fail(error):
                Assert.fail();
        }
    }

    function testParams(async:Async) {
        httpServer.onRequest = (httpRequest, httpResponse) -> {
            Assert.equals("/foo/bar", httpRequest.url.path);
            Assert.equals("GET", httpRequest.method);
            Assert.equals("value1", httpRequest.queryParams.get("param1"));
            Assert.equals("value2", httpRequest.queryParams.get("param2"));
            httpResponse.write("this is the response");
            return Success(httpResponse);
        };

        var client = new HttpClient();
        switch(client.get('${protocol}://localhost:${port}/foo/bar?param1=value1&param2=value2')) 
        {
            case Success(response):
                Assert.equals("this is the response", response.bodyAsString);
                async.done();
            case Fail(error):
                Assert.fail();
        };
    }

    function testParamsAlt(async:Async) {
        httpServer.onRequest = (httpRequest, httpResponse) -> {
            Assert.equals("/foo/bar", httpRequest.url.path);
            Assert.equals("GET", httpRequest.method);
            Assert.equals("value1", httpRequest.queryParams.get("param1"));
            Assert.equals("value2", httpRequest.queryParams.get("param2"));
            httpResponse.write("this is the response");
            return Success(httpResponse);
        };

        var client = new HttpClient();
        switch (client.get('${protocol}://localhost:${port}/foo/bar', ["param1" => "value1", "param2" => "value2"])) 
        {
            case Success(response):
                Assert.equals("this is the response", response.bodyAsString);
                async.done();
            case Fail(error):
                Assert.fail();
        };
    }

    function testHeaders(async:Async) {
        httpServer.onRequest = (httpRequest, httpResponse) -> {
            Assert.equals("/foo/bar", httpRequest.url.path);
            Assert.equals("GET", httpRequest.method);
            Assert.equals("header_value1", httpRequest.headers.get("header1"));
            Assert.equals("header_value2", httpRequest.headers.get("header2"));
            httpResponse.write("this is the response");
            return Success(httpResponse);
        };

        var client = new HttpClient();
        switch(client.get('${protocol}://localhost:${port}/foo/bar', null, ["header1" => "header_value1", "header2" => "header_value2"])) 
        {
            case Success(response):
                Assert.equals("this is the response", response.bodyAsString);
                async.done();
            case Fail(error):
                Assert.fail();
        };
    }

    function testBody(async:Async) {
        httpServer.onRequest = (httpRequest, httpResponse) -> {
            Assert.equals("/foo/bar", httpRequest.url.path);
            Assert.equals("POST", httpRequest.method);
            Assert.equals("this is the request body", httpRequest.body);
            httpResponse.write("this is the response");
            return Success(httpResponse);
        };

        var client = new HttpClient();
        switch(client.post('${protocol}://localhost:${port}/foo/bar', "this is the request body")) 
        {
            case Success(response):
                Assert.equals("this is the response", response.bodyAsString);
                async.done();
            case Fail(error):
                Assert.fail();
        };
    }

    function testException(async:Async) {
        httpServer.onRequest = (httpRequest, httpResponse) -> {
            Assert.equals("/foo/bar", httpRequest.url.path);
            Assert.equals("GET", httpRequest.method);

            throw "this is an exception";
        };

        var client = new HttpClient();
        switch (client.get('${protocol}://localhost:${port}/foo/bar')) 
        {
            case Success(response):
                Assert.fail();
            case Fail(error):
                Assert.equals("Http Error #500", error.message);
                Assert.equals("this is an exception", error.bodyAsString);
                Assert.equals(500, error.httpStatus);
                async.done();
        };
    }


    function testError(async:Async) {
        httpServer.onRequest = (httpRequest, httpResponse) -> {
            Assert.equals("/foo/bar", httpRequest.url.path);
            Assert.equals("GET", httpRequest.method);

            var httpError = new HttpError("this is the error message", 502);
            httpError.body = Bytes.ofString("this is the error body");
            return Fail(httpError);
        };

        var client = new HttpClient();
        switch(client.get('${protocol}://localhost:${port}/foo/bar')) 
        {
            case Success(response):
                Assert.fail();
            case Fail(error):
                Assert.equals("Http Error #502", error.message);
                Assert.equals("this is the error body", error.bodyAsString);
                Assert.equals(502, error.httpStatus);
                async.done();
        };
    }
}