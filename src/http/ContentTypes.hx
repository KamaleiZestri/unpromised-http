package http;

/**
    More available at https://www.iana.org/assignments/media-types
**/
enum abstract ContentTypes(String) from String to String {
    var ApplicationJson = "application/json";
    var TextPlain = "text/plain";
    var FormUrlEncoded = "application/x-www-form-urlencoded";
    var CSS = "text/css";
    var Javascript = "application/javascript";
    var SVG = "image/svg+xml";
    var PNG = "image/png";
}