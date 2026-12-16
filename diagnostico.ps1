
Add-Type -AssemblyName UIAutomationClient
Add-Type -AssemblyName UIAutomationTypes

$processo = Get-Process -Name "WhatsApp.Root" |
    Where-Object { $_.MainWindowHandle -ne 0 } |
    Select-Object -First 1

if (-not $processo) {
    Write-Host "WhatsApp nao encontrado."
    exit
}

$janela = [System.Windows.Automation.AutomationElement]::FromHandle(
    $processo.MainWindowHandle
)

$walker = [System.Windows.Automation.TreeWalker]::ControlViewWalker

function Examinar($elemento, $nivel) {
    if ($nivel -gt 8) { return }

    try {
        $nome = $elemento.Current.Name
        $tipo = $elemento.Current.ControlType.ProgrammaticName

        if ($nome -or $tipo) {
            Write-Host (" " * ($nivel * 2) + "$tipo : $nome")
        }

        $filho = $walker.GetFirstChild($elemento)

        while ($filho) {
            Examinar $filho ($nivel + 1)
            $filho = $walker.GetNextSibling($filho)
        }
    }
    catch {}
}

Examinar $janela 0
