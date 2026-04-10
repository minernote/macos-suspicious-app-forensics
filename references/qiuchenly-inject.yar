rule suspicious_qiuchenly_inject
{
  meta:
    description = "Focused heuristic for QiuChenly/CoreInject-style patch injection artifacts"
    author = "Hermes Agent"
    confidence = "heuristic"

  strings:
    $a = "CoreInject.dylib" ascii wide
    $b = "QiuChenly" ascii wide
    $c = "openInjectGUI:" ascii wide
    $d = "func__readLicenseInfo:" ascii wide
    $e = "licenseValid" ascii wide
    $f = "patchVersion" ascii wide
    $g = "willPerformHTTPRedirection" ascii wide

  condition:
    2 of them
}
