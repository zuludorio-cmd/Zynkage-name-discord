@echo off
chcp 65001 >nul
title ZYNKAGE
set "ZYN=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex (((Get-Content -LiteralPath $env:ZYN -Raw -Encoding UTF8) -split '#P[S]#')[1])"
if errorlevel 1 pause
exit /b
#PS#

$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# ativa as cores no console do Windows
$k = Add-Type -Name K -Namespace Z -PassThru -MemberDefinition '
[DllImport("kernel32.dll")] public static extern IntPtr GetStdHandle(int n);
[DllImport("kernel32.dll")] public static extern bool GetConsoleMode(IntPtr h, out uint m);
[DllImport("kernel32.dll")] public static extern bool SetConsoleMode(IntPtr h, uint m);'
$h = $k::GetStdHandle(-11); $m = 0
if ($k::GetConsoleMode($h, [ref]$m)) { $null = $k::SetConsoleMode($h, $m -bor 4) }

$e = [char]27
$ROSA = "$e[38;2;255;105;180m"; $FORTE = "$e[38;2;255;20;147m"
$CLARO = "$e[38;2;255;182;213m"; $ESCURO = "$e[38;2;150;60;105m"

$CONVITE = 'https://discord.gg/yhMYKcDbm5'
$GITHUB = ''   # opcional: coloque o link do seu GitHub aqui
$URL = 'https://discord.com/api/v9/unique-username/username-attempt-unauthed'
$LIMITE = 30

$BANNER = @'
███████╗██╗   ██╗███╗   ██╗██╗  ██╗ █████╗  ██████╗ ███████╗
╚══███╔╝╚██╗ ██╔╝████╗  ██║██║ ██╔╝██╔══██╗██╔════╝ ██╔════╝
  ███╔╝  ╚████╔╝ ██╔██╗ ██║█████╔╝ ███████║██║  ███╗█████╗
 ███╔╝    ╚██╔╝  ██║╚██╗██║██╔═██╗ ██╔══██║██║   ██║██╔══╝
███████╗   ██║   ██║ ╚████║██║  ██╗██║  ██║╚██████╔╝███████╗
╚══════╝   ╚═╝   ╚═╝  ╚═══╝╚═╝  ╚═╝╚═╝  ╚═╝ ╚═════╝ ╚══════╝
'@
$PT = -split 'ace aco ala ama ano apa ave boa boi bom cal cao ceu cor dom ema eco elo era fel fim flor foz gel giz ira ita lar lei luz mae mal mar mel mes nau noz oca ode oro paz pia rei rio rol sal sol som sul tez uva vau voz alma alva anjo arco asas aura azul bala bela brio bruma caos casa cedo cisne cofre coral dado deus doce duna elmo fada faro fase fato fera figo fogo gala gato gelo gema giro gume hera hino iris jade joia lado lago lama leal lince lira lobo lodo lua luar lume mago mapa mito mola musa nata neon neve nexo nono nuvem onda onix orla ouro ovni paje pena pira puro raio ramo raro reza rima riso rosa rubi ruga runa sapo seda seta sina soar solo sopa sutil teia tela tigre toca trevo tufo urso vale vaso vela vento veu vida vila vime voar vulto zelo zero zinco abismo alvorada arcano aurora breu celeste cometa crepusculo efemero enigma eterno fagulha fulgor galaxia limiar miragem nebulosa obsidiana orvalho penumbra quimera relampago resquicio serafim sereno silhueta sublime tormenta vendaval vertigem'
$EN = -split 'ace aim air ant arc ash axe bat bay bee bow cat cry dew dim dot dusk elf elm emo era eve fang fig fin fog fox fur gem gum hex ice imp ink ivy jar jaw jet joy key koi lux map max neo net nyx oak odd orb ore owl paw pix ray rex rot rue sea sky spy sun urn vex vow web wit yew zap zed zen zip apex aqua aura bane bite blur bolt bone byte calm claw coal cold cove crow dark dawn dead dire doom dove drip dune dust echo envy epic fade fate fawn fear fire flux foam frog fury gale gaze glow grim hail halo haze hive hope howl hush iris iron jade jinx king kite lace lake lava leaf lime lion lone loop lore luck luna lure lynx mage mask mist moon moss moth myth nest nova null onyx opal pale pine pure rage rain rave rift risk rose ruby rune rust sage salt scar seal shy silk sin snow soft soul star sway tide toad tomb veil vein vibe vine void volt wave wild wind wing wisp wolf yarn zero abyss aether cinder crimson eclipse ember enigma ethereal eternal glimmer halcyon labyrinth lullaby mirage nebula nocturne oblivion phantom quasar requiem reverie serenity silhouette solstice tempest twilight vertigo wanderer whisper zenith'

function Cor($t, $c = $ROSA) { Write-Host "$c$t$e[0m" }
function Perguntar($t) {
    Write-Host -NoNewline "$CLARO$t$FORTE"
    "$([Console]::ReadLine())".Trim().ToLower()
}

function Tela {
    Clear-Host
    Cor ('=' * 70)
    Cor $BANNER $FORTE
    Cor ">> >> Discord: $CONVITE"
    if ($GITHUB) { Cor ">> >> GitHub: $GITHUB" }
    Cor ">> >> v1.0`n"
    Cor '> 1 ) Checar lista de nomes (nomes.txt)' $CLARO
    Cor '> 2 ) Gerar nicks em português' $CLARO
    Cor '> 3 ) Gerar nicks em inglês' $CLARO
    Cor '> 4 ) Gerar nicks de 3 letras' $CLARO
    Cor '> 5 ) Gerar nicks de 4 letras' $CLARO
    Cor "> 0 ) Sair`n" $CLARO
    Cor ('=' * 70)
}

function Quantidade {
    $n = 0
    if (-not [int]::TryParse((Perguntar "Quantos nicks? (1-$LIMITE): "), [ref]$n)) { $n = 10 }
    [Math]::Max(1, [Math]::Min($n, $LIMITE))
}

function Sortear($lista, $n) { $lista | Sort-Object -Unique | Get-Random -Count $n }

function Aleatorio($tam) {
    $v = 'aeiouy'; $c = 'bcdfghjklmnpqrstvwxz'
    $ini = Get-Random -Maximum 2
    -join (0..($tam - 1) | ForEach-Object {
        $s = if (($_ + $ini) % 2) { $v } else { $c }
        $s[(Get-Random -Maximum $s.Length)]
    })
}

function Curtos($tam) {
    $tipo = Perguntar 'Tipo: (1) português  (2) inglês  (3) letras aleatórias: '
    $n = Quantidade
    if ($tipo -eq '1') { return Sortear ($PT | Where-Object { $_.Length -eq $tam }) $n }
    if ($tipo -eq '2') { return Sortear ($EN | Where-Object { $_.Length -eq $tam }) $n }
    $nomes = @{}
    while ($nomes.Count -lt $n) { $nomes[(Aleatorio $tam)] = 1 }
    $nomes.Keys
}

function LerLista {
    $arq = Join-Path (Split-Path $env:ZYN) 'nomes.txt'
    if (-not (Test-Path -LiteralPath $arq)) {
        Cor 'Crie um arquivo nomes.txt (um nome por linha) na mesma pasta.'
        return
    }
    Get-Content -LiteralPath $arq -Encoding UTF8 | ForEach-Object { $_.Trim().ToLower() } |
        Where-Object { $_ } | Select-Object -First $LIMITE
}

# $true = livre, $false = em uso ou recusado, $null = não deu para checar
function Disponivel($nome) {
    $json = @{ username = $nome } | ConvertTo-Json
    foreach ($t in 1..3) {
        try {
            $r = Invoke-RestMethod -Uri $URL -Method Post -Body $json -ContentType 'application/json' -TimeoutSec 10
            if ($null -eq $r.taken) { return $null }
            return (-not $r.taken)
        } catch {
            $status = [int]$_.Exception.Response.StatusCode
            if ($status -eq 429) {
                $espera = 30
                try { $espera = [Math]::Ceiling(($_.ErrorDetails.Message | ConvertFrom-Json).retry_after) } catch {}
                Cor "Discord pediu para esperar ${espera}s..." $ESCURO
                Start-Sleep -Seconds ($espera + 1)
                continue
            }
            if ($status -eq 400) { return $false }
            return $null
        }
    }
    return $null
}

function UsarNome($livres) {
    if (-not $livres.Count) { return }
    Write-Host ''
    for ($i = 0; $i -lt $livres.Count; $i++) { Cor "  $($i + 1)) $($livres[$i])" }
    $esc = 0
    if (-not [int]::TryParse((Perguntar 'Qual quer usar? (número ou Enter para pular): '), [ref]$esc)) { return }
    if ($esc -lt 1 -or $esc -gt $livres.Count) { return }
    $nome = $livres[$esc - 1]
    try {
        Set-Clipboard -Value $nome
        Cor "`n'$nome' copiado!" $FORTE
        Start-Process 'discord://'
    } catch { Cor "`nSe precisar, copie o nome manualmente: $nome" }
    Cor 'No Discord: Configurações > Minha conta > Nome de usuário > Editar'
    Cor 'Cole com Ctrl+V, confirme sua senha e salve.'
}

function Checar($nomes) {
    $livres = @(); $erros = 0; $primeiro = $true
    $relogio = [Diagnostics.Stopwatch]::StartNew()
    foreach ($nome in $nomes) {
        if (-not $primeiro) { Start-Sleep -Milliseconds 2500 }
        $primeiro = $false
        $res = Disponivel $nome
        if ($res -eq $true) { $livres += $nome; $erros = 0; Cor "[LIVRE]   $nome" $FORTE }
        elseif ($res -eq $false) { $erros = 0; Cor "[em uso]  $nome" $ESCURO }
        else {
            $erros++; Cor "[erro]    $nome" $CLARO
            if ($erros -eq 3) { Cor 'O Discord não está respondendo. Tente mais tarde.'; break }
        }
    }
    Cor "`nConcluído em $([int]$relogio.Elapsed.TotalSeconds) segundos"
    $txt = if ($livres.Count) { $livres -join ', ' } else { 'nenhum' }
    Cor "Nomes livres: $txt" $FORTE
    UsarNome $livres
}

while ($true) {
    Tela
    $op = Perguntar "`n>> "
    if ($op -eq '0') { break }
    $nomes = switch ($op) {
        '1' { LerLista }
        '2' { Sortear $PT (Quantidade) }
        '3' { Sortear $EN (Quantidade) }
        '4' { Curtos 3 }
        '5' { Curtos 4 }
        default { $null }
    }
    if ($op -notmatch '^[1-5]$') { continue }
    if ($nomes) { Write-Host ''; Checar @($nomes) }
    $null = Perguntar "`nPressione Enter para voltar ao menu..."
}
Write-Host -NoNewline "$e[0m"
