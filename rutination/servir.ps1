# Servidor HTTP para Rutination - PowerShell
# Abre http://localhost:8080 en tu navegador (PC)
# Para tu celular: necesitas HTTPS, usa las instrucciones abajo

$port = 8080
$root = Split-Path -Parent $MyInvocation.MyCommand.Path

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$port/")
$listener.Start()
Write-Host "Rutination corriendo en http://localhost:$port/"
Write-Host "Presiona Ctrl+C para detener"

while ($listener.IsListening) {
    $context = $listener.GetContext()
    $req = $context.Request
    $res = $context.Response

    $path = $req.Url.AbsolutePath
    if ($path -eq "/") { $path = "/index.html" }

    $file = Join-Path $root $path.TrimStart("/")
    if (Test-Path $file) {
        $content = [System.IO.File]::ReadAllBytes($file)
        $ext = [System.IO.Path]::GetExtension($file)
        $mime = @{
            ".html" = "text/html; charset=utf-8"
            ".js" = "text/javascript"
            ".css" = "text/css"
            ".json" = "application/json"
            ".svg" = "image/svg+xml"
            ".png" = "image/png"
        }[$ext] -replace "$", ""
        if (-not $mime) { $mime = "application/octet-stream" }

        $res.ContentType = $mime
        $res.ContentLength64 = $content.Length
        $res.OutputStream.Write($content, 0, $content.Length)
    } else {
        $res.StatusCode = 404
        $data = [System.Text.Encoding]::UTF8.GetBytes("404 - No encontrado")
        $res.OutputStream.Write($data, 0, $data.Length)
    }
    $res.OutputStream.Close()
}
$listener.Stop()
