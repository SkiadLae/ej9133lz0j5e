package main
import("fmt";"net/http";"net/http/httputil";"net/url";"os";"os/exec";"strings")
func main(){
 c:=exec.Command("/core","-config","/c.json");c.Stdout=os.Stdout;c.Stderr=os.Stderr;fmt.Println(c.Start())
 u,_:=url.Parse("http://127.0.0.1:18080");p:=httputil.NewSingleHostReverseProxy(u)
 http.HandleFunc("/",func(w http.ResponseWriter,r *http.Request){if !strings.HasPrefix(r.URL.Path,"/k7m2x9q4w"){w.Write([]byte("ok"));return};p.ServeHTTP(w,r)})
 http.ListenAndServe(":8080",nil)
}
