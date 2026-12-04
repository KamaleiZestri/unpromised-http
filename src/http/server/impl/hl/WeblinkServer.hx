package http.server.impl.hl;

import http.server.impl.HttpServerBase;
import weblink.Weblink;

using StringTools;

class WeblinkServer extends HttpServerBase
{
    public var app:Weblink;

    public function new(options:HttpServerOptions = null) 
    {
        super(options);
        app = new Weblink();
        app.get("/", processRequest);        
        app.get("/:", processRequest);        
        app.put("/", processRequest);        
        app.put("/:", processRequest);        
        app.post("/", processRequest);        
        app.post("/:", processRequest);        
        app.head("/", processRequest);        
        app.head("/:", processRequest);        
    }

    override public function start(?address:String = "0.0.0.0", port:Int) 
    {
        app.listen(address,port);
    }

    override public function stop() 
    {
        app.close();
    }

    /**
        Transmute Weblink Request into HttpRequest
    **/
    private function weblinkRequestToHttpRequest(webreq:weblink.Request):HttpRequest
    {
        var req = new HttpRequest();
        req.method = Std.string(webreq.method);
        req.url = webreq.baseUrl + webreq.path;
        req.headers = new Map<String,Any>();
        for (key => value in webreq.headers.keyValueIterator())
        {
            req.headers[key] = value;
        }

        req.remoteAddress = webreq.ip;
        req.body = webreq.data; 
        req.queryParams = req.url.queryParams;

        return req;
    }

    private function processRequest(weblinkRequest:weblink.Request, weblinkResponse:weblink.Response)
    {
        var req = weblinkRequestToHttpRequest(weblinkRequest);
        var res = new HttpResponse();
        res.httpStatus = HttpStatus.Success;
        res.headers = [];

        var opt:HttpOption;
        try
        {
            opt = onRequest(req, res);
        }
        catch(err)
        {
            var httpError = new HttpError();
            httpError.httpStatus = 500;
            httpError.message = err.message;
            opt = Fail(httpError);
        }

        switch (opt)
        {
            case Success(response): 
            {
                //Apply status
                weblinkResponse.status = response.httpStatus;

                //Apply headers
                weblinkResponse.headers.clear();
                if (response.headers == null)
                    response.headers = [];
                if (response.headers.get(StandardHeaders.ContentType) == null)
                    response.headers.set(StandardHeaders.ContentType, ContentTypes.TextPlain);

                for (key => value in response.headers.keyValueIterator())
                {
                    weblinkResponse.headers.add(key,value);
                }

                //Send
                weblinkResponse.sendBytes(response.body);
            }
            case Fail(error): 
            {
                //Apply status
                weblinkResponse.status = error.httpStatus;

                //Apply headers
                weblinkResponse.headers.clear();
                if (error.headers == null)
                    error.headers = [];
                if (error.headers.get(StandardHeaders.ContentType) == null)
                    error.headers.set(StandardHeaders.ContentType, ContentTypes.TextPlain);

                for (key => value in error.headers.keyValueIterator())
                {
                    weblinkResponse.headers.add(key,value);
                }

                //Send
                if (error.body != null)
                    weblinkResponse.sendBytes(error.body);
                else 
                    weblinkResponse.send(error.message);
            }
        }
    }
}
