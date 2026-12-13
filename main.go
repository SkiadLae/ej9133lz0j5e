package main
import("fmt";"io";"net";"net/http";"os";"os/exec";"strings")
func main(){
 c:=exec.Command("/core","-config","/c.json");c.Stdout=os.Stdout;c.Stderr=os.Stderr;println("start",fmt.Sprint(c.Start()));go func(){println("core exit",c.Wait().Error())}()
 http.HandleFunc("/",func(w http.ResponseWriter,r *http.Request){
  if r.URL.Path=="/d"{c,e:=net.Dial("tcp","127.0.0.1:18080");w.Write([]byte(fmt.Sprint(c,e)));return};if !strings.HasPrefix(r.URL.Path,"/k7m2x9q4w"){w.Write([]byte("ok"));return}
  req,_:=http.NewRequest(r.Method,"http://127.0.0.1:18080"+r.URL.RequestURI(),r.Body)
  req.Header=r.Header
  resp,err:=http.DefaultClient.Do(req);if err!=nil{w.WriteHeader(502);return}
  defer resp.Body.Close()
  for k,v:=range resp.Header{for _,x:=range v{w.Header().Add(k,x)}}
  w.WriteHeader(resp.StatusCode);io.Copy(w,resp.Body)
 })
 http.ListenAndServe(":8080",nil)
}
