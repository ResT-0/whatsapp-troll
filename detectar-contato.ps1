
Add-Type -AssemblyName UIAutomationClient
Add-Type -AssemblyName UIAutomationTypes

$processo = Get-Process -Name "WhatsApp.Root" |
    Where-Object { $_.MainWindowHandle -ne 0 } |
    Select-Object -First 1

if (-not $processo) {
    exit
}

$janela = [System.Windows.Automation.AutomationElement]::FromHandle(
    $processo.MainWindowHandle
)

$walker = [System.Windows.Automation.TreeWalker]::ControlViewWalker

function Examinar($elemento) {
    try {
        if ($elemento.Current.ControlType -eq
            [System.Windows.Automation.ControlType]::Text) {

            $nome = $elemento.Current.Name

            if ($nome) {
                Write-Output $nome
            }
        }

        $filho = $walker.GetFirstChild($elemento)

        while ($filho) {
            Examinar $filho
            $filho = $walker.GetNextSibling($filho)
        }
    }
    catch {}
}

Examinar $janela
