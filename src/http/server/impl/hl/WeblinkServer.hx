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
        app.put("/", processRequest);        
        app.post("/", processRequest);        
        app.head("/", processRequest);        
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
        Parse an entire ?string=example&failure+result=false into a map.    
    **/
    private function parseQueryParams(query:String):Map<String,Any>
    {
        var data:Map<String, String> = [];

        var querySplit = query.split("?");
        //exit if no values in query or query not initiated.
        if (querySplit.length <=1)
            return [];

        querySplit.shift();
        query = querySplit.join("");


        var parameters:Array<String> = query.split("&");
		for (param in parameters) 
        {
			var pair:Array<String> = param.split("=");
			if (pair[0] != null && pair[1] != null)
				data.set(pair[0].urlDecode(), pair[1].urlDecode());
		}

		return data;
    }

    /**
        Transmute Weblink Request into HttpRequest
    **/
    private function weblinkRequestToHttpRequest(webreq:weblink.Request):HttpRequest
    {
        var req = new HttpRequest();
        req.method = Std.string(webreq.method);
        req.url = webreq.baseUrl;
        req.headers = new Map<String,Any>();
        for (key => value in webreq.headers.keyValueIterator())
        {
            req.headers[key] = value;
        }

        req.remoteAddress = webreq.ip;
        req.body = webreq.data; 
        req.queryParams = parseQueryParams(webreq.path);

        return req;
    }

    private function processRequest(weblinkRequest:weblink.Request, weblinkResponse:weblink.Response)
    {
        var req = weblinkRequestToHttpRequest(weblinkRequest);
        var res = new HttpResponse();
        res.httpStatus = HttpStatus.Success;
        res.headers = [];
        res.headers.set(StandardHeaders.ContentType, ContentTypes.TextPlain);

        switch (onRequest(req, res))
        {
            case Success(response): 
            {
                weblinkResponse.status = response.httpStatus;
                if (response.headers != null)
                {
                    for (key => value in response.headers.keyValueIterator())
                    {
                        weblinkResponse.headers.add(key,value);
                    }
                }
                weblinkResponse.send(response.bodyAsString);
            }
            case Fail(error): 
            {
                weblinkResponse.status = error.httpStatus;
                if (error.headers != null)
                {
                    for (key => value in error.headers.keyValueIterator())
                    {
                        weblinkResponse.headers.add(key,value);
                    }
                }
                weblinkResponse.send(error.bodyAsString);
            }
        }
    }
}
