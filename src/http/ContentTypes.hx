package http;

/**
    More available at https://www.iana.org/assignments/media-types
**/
enum abstract ContentTypes(String) from String to String {
    var ApplicationJson = "application/json";
    var FormUrlEncoded = "application/x-www-form-urlencoded";
    var Javascript = "application/javascript";

    var Ttf = "font/ttf";
    var Woff2 = "font/woff2";

    var Html = "text/html";
    var Css = "text/css";
    var TextPlain = "text/plain";

    var Jpg = "image/jpeg";
    var Png = "image/png";
    var Svg = "image/svg+xml";
}