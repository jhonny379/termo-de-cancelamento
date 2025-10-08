Param(
    [string]$Root = "c:\Users\meuno\Desktop\sites\santa ana",
    [string]$Port = "5500"
)

Add-Type -AssemblyName System.Web
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$Port/")
$listener.Start()
Write-Output "Preview server started: http://localhost:$Port/"

while ($true) {
    $context = $listener.GetContext()
    $req = $context.Request
    $resp = $context.Response

    $localPath = [System.Web.HttpUtility]::UrlDecode($req.Url.AbsolutePath.TrimStart('/'))
    if ([string]::IsNullOrEmpty($localPath)) { $localPath = 'index.html' }
    $file = Join-Path $Root $localPath

    if (Test-Path $file -PathType Leaf) {
        $bytes = [System.IO.File]::ReadAllBytes($file)
        $ext = [System.IO.Path]::GetExtension($file).ToLower()
        switch ($ext) {
            '.html' { $resp.ContentType = 'text/html' }
            '.css'  { $resp.ContentType = 'text/css' }
            '.js'   { $resp.ContentType = 'application/javascript' }
            '.svg'  { $resp.ContentType = 'image/svg+xml' }
            '.jpg'  { $resp.ContentType = 'image/jpeg' }
            '.jpeg' { $resp.ContentType = 'image/jpeg' }
            '.webp' { $resp.ContentType = 'image/webp' }
            default { $resp.ContentType = 'application/octet-stream' }
        }
        $resp.OutputStream.Write($bytes, 0, $bytes.Length)
    } else {
        $resp.StatusCode = 404
        $bytes = [System.Text.Encoding]::UTF8.GetBytes('Not Found')
        $resp.OutputStream.Write($bytes, 0, $bytes.Length)
    }
    $resp.Close()
}