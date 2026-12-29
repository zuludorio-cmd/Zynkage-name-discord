$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch {}
try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch {}
try { $Host.UI.RawUI.WindowTitle = 'ZYNKAGE' } catch {}

# ativa cores no console clássico do Windows (cmd.exe antigo)
try {
    $k = Add-Type -Name K -Namespace Z -PassThru -MemberDefinition '
    [DllImport("kernel32.dll")] public static extern IntPtr GetStdHandle(int n);
    [DllImport("kernel32.dll")] public static extern bool GetConsoleMode(IntPtr h, out uint m);
    [DllImport("kernel32.dll")] public static extern bool SetConsoleMode(IntPtr h, uint m);'
    $hnd = $k::GetStdHandle(-11); $mode = 0
    if ($k::GetConsoleMode($hnd, [ref]$mode)) { $null = $k::SetConsoleMode($hnd, $mode -bor 4) }
} catch {}

$e = [char]27
$ROSA      = "$e[38;2;255;105;180m"
$FORTE     = "$e[38;2;255;20;147m"
$CLARO     = "$e[38;2;255;182;213m"
$VERDE     = "$e[38;2;80;220;120m"
$VERMELHO  = "$e[38;2;230;70;70m"
$BRANCO    = "$e[97m"
$RESET     = "$e[0m"

$CONVITE   = 'https://discord.gg/yhMYKcDbm5'
$GITHUB    = 'https://github.com/zuludorio-cmd'
$URL       = 'https://discord.com/api/v9/unique-username/username-attempt-unauthed'
$PAUSA_MS  = 1300

$BANNER = @'
███████╗██╗   ██╗███╗   ██╗██╗  ██╗ █████╗  ██████╗ ███████╗
╚══███╔╝╚██╗ ██╔╝████╗  ██║██║ ██╔╝██╔══██╗██╔════╝ ██╔════╝
  ███╔╝  ╚████╔╝ ██╔██╗ ██║█████╔╝ ███████║██║  ███╗█████╗
 ███╔╝    ╚██╔╝  ██║╚██╗██║██╔═██╗ ██╔══██║██║   ██║██╔══╝
███████╗   ██║   ██║ ╚████║██║  ██╗██║  ██║╚██████╔╝███████╗
╚══════╝   ╚═╝   ╚═╝  ╚═══╝╚═╝  ╚═╝╚═╝  ╚═╝ ╚═════╝ ╚══════╝
'@

function Cor($t, $c = $ROSA) { Write-Host "$c$t$RESET" }

function Perguntar($t) {
    Write-Host -NoNewline "$CLARO$t$FORTE"
    $r = [Console]::ReadLine()
    if ($null -eq $r) { return '' }
    Write-Host -NoNewline $RESET
    $r.Trim().ToLower()
}

function Tela {
    Clear-Host
    Cor ('=' * 70) $BRANCO
    Cor $BANNER $FORTE
    Cor ">> >> Discord: $CONVITE"
    if ($GITHUB) { Cor ">> >> GitHub: $GITHUB" }
    Cor ">> >> v2.0`n"
    Cor '> 1 ) Checar lista de nomes (nomes.txt)' $CLARO
    Cor '> 2 ) Gerar nicks de 3 letras (infinito)' $CLARO
    Cor '> 3 ) Gerar nicks de 4 letras (infinito)' $CLARO
    Cor "> 0 ) Sair`n" $CLARO
    Cor ('=' * 70) $BRANCO
}

function Letras($estilo) {
    if ($estilo -eq 'en') { return 'aeiouy', 'bcdfgklmnprstvz' }
    return 'aeiou', 'bcdfglmnprstv'
}

function NomeAleatorio($tam, $estilo) {
    $par = Letras $estilo
    $v = $par[0]; $c = $par[1]
    $ini = Get-Random -Maximum 2
    -join (0..($tam - 1) | ForEach-Object {
        $s = if (($_ + $ini) % 2) { $v } else { $c }
        $s[(Get-Random -Maximum $s.Length)]
    })
}

# $true = livre, $false = em uso ou recusado, $null = não deu para checar
# "bloqueado" = $true quando o Discord pediu uma espera longa (é hora de parar, não de travar o programa)
$script:BLOQUEADO = $false

function Disponivel($nome) {
    $json = @{ username = $nome } | ConvertTo-Json
    for ($t = 1; $t -le 3; $t++) {
        try {
            $r = Invoke-RestMethod -Uri $URL -Method Post -Body $json -ContentType 'application/json' -TimeoutSec 10
            if ($null -eq $r.taken) { return $null }
            return (-not $r.taken)
        } catch {
            $resp = $_.Exception.Response
            $status = 0
            if ($resp) { try { $status = [int]$resp.StatusCode } catch {} }
            if ($status -eq 429) {
                $espera = 30
                try { $espera = [Math]::Ceiling(([double](($_.ErrorDetails.Message | ConvertFrom-Json).retry_after))) } catch {}
                if ($espera -gt 20) {
                    Cor "`nO Discord bloqueou consultas por um tempo (pediu $([int]($espera/60)) min de espera)." $CLARO
                    Cor "Isso acontece quando se testa muitos nomes seguidos. Espere um pouco e tente de novo mais tarde." $CLARO
                    $script:BLOQUEADO = $true
                    return $null
                }
                Cor "Discord pediu para esperar ${espera}s..." $CLARO
                Start-Sleep -Seconds ($espera + 1)
                continue
            }
            if ($status -eq 400) { return $false }
            return $null
        }
    }
    return $null
}

function Cabecalho {
    Clear-Host
    Cor ('=' * 70) $BRANCO
    Cor "Gerando nicks... aperte ENTER para parar`n" $CLARO
    Write-Host ("{0,-35}{1}" -f 'EM USO', 'LIVRE') -ForegroundColor White
    Cor ('-' * 70) $BRANCO
}

function MostrarResultado($nome, $res) {
    if ($res -eq $true) {
        Write-Host ("{0,-35}" -f '') -NoNewline
        Write-Host "$VERDE$nome$RESET"
        return $true
    } elseif ($res -eq $false) {
        Write-Host "$VERMELHO$nome$RESET"
    }
    return $false
}

function EscolherLivre($livres) {
    if (-not $livres -or $livres.Count -eq 0) { return }
    Write-Host ''
    for ($i = 0; $i -lt $livres.Count; $i++) { Cor "  $($i + 1)) $($livres[$i])" $VERDE }
    $esc = 0
    if (-not [int]::TryParse((Perguntar 'Qual quer usar? (número ou Enter para pular): '), [ref]$esc)) { return }
    if ($esc -lt 1 -or $esc -gt $livres.Count) { return }
    $nome = $livres[$esc - 1]
    try {
        Set-Clipboard -Value $nome
        Cor "`n'$nome' copiado!" $FORTE
        Start-Process 'discord://'
    } catch {
        Cor "`nSe precisar, copie o nome manualmente: $nome"
    }
    Cor 'No Discord: Configurações > Minha conta > Nome de usuário > Editar'
    Cor 'Cole com Ctrl+V, confirme sua senha e salve.'
}

function GerarInfinito($tam) {
    Cabecalho
    $script:BLOQUEADO = $false
    $estilos = @('pt', 'en')
    $i = 0
    $livres = New-Object System.Collections.Generic.List[string]
    while ($true) {
        if ([Console]::KeyAvailable) {
            $tecla = [Console]::ReadKey($true)
            if ($tecla.Key -eq [ConsoleKey]::Enter) { break }
        }
        $estilo = $estilos[$i % 2]; $i++
        $nome = NomeAleatorio $tam $estilo
        $res = Disponivel $nome
        if ($script:BLOQUEADO) { break }
        if (MostrarResultado $nome $res) { $livres.Add($nome) }
        Start-Sleep -Milliseconds $PAUSA_MS
    }
    EscolherLivre $livres
    Perguntar "`nPressione Enter para voltar ao menu..." | Out-Null
}

function LerLista {
    $arq = Join-Path (Get-Location) 'nomes.txt'
    if (-not (Test-Path -LiteralPath $arq)) {
        Cor 'Crie um arquivo nomes.txt (um nome por linha) nesta mesma pasta onde você rodou o comando.'
        Perguntar "`nPressione Enter para voltar..." | Out-Null
        return
    }
    $nomes = Get-Content -LiteralPath $arq -Encoding UTF8 |
        ForEach-Object { $_.Trim().ToLower() } | Where-Object { $_ } | Select-Object -First 30
    Cabecalho
    $script:BLOQUEADO = $false
    $livres = New-Object System.Collections.Generic.List[string]
    foreach ($nome in $nomes) {
        $res = Disponivel $nome
        if ($script:BLOQUEADO) { break }
        if (MostrarResultado $nome $res) { $livres.Add($nome) }
        Start-Sleep -Milliseconds $PAUSA_MS
    }
    EscolherLivre $livres
    Perguntar "`nPressione Enter para voltar ao menu..." | Out-Null
}

while ($true) {
    Tela
    $op = Perguntar "`n>> "
    if ($op -eq '0') { break }
    switch ($op) {
        '1' { LerLista }
        '2' { GerarInfinito 3 }
        '3' { GerarInfinito 4 }
    }
}
Write-Host -NoNewline $RESET
