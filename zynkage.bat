"""ZYNKAGE - gerador e verificador de nicks do Discord (Windows / CMD)."""
import json
import os
import random
import subprocess
import time
import urllib.error
import urllib.request

CONVITE = "https://discord.gg/yhMYKcDbm5"
GITHUB = ""  # opcional: coloque o link do seu GitHub aqui
URL = "https://discord.com/api/v9/unique-username/username-attempt-unauthed"
PAUSA = 1.3   # segundos entre consultas (diminuir mais pode causar bloqueio)
LIMITE = 30   # máximo de nomes por rodada

ROSA = "\033[38;2;255;105;180m"
ROSA_FORTE = "\033[38;2;255;20;147m"
ROSA_CLARO = "\033[38;2;255;182;213m"
ROSA_ESCURO = "\033[38;2;150;60;105m"
RESET = "\033[0m"

BANNER = r"""
███████╗██╗   ██╗███╗   ██╗██╗  ██╗ █████╗  ██████╗ ███████╗
╚══███╔╝╚██╗ ██╔╝████╗  ██║██║ ██╔╝██╔══██╗██╔════╝ ██╔════╝
  ███╔╝  ╚████╔╝ ██╔██╗ ██║█████╔╝ ███████║██║  ███╗█████╗
 ███╔╝    ╚██╔╝  ██║╚██╗██║██╔═██╗ ██╔══██║██║   ██║██╔══╝
███████╗   ██║   ██║ ╚████║██║  ██╗██║  ██║╚██████╔╝███████╗
╚══════╝   ╚═╝   ╚═╝  ╚═══╝╚═╝  ╚═╝╚═╝  ╚═╝ ╚═════╝ ╚══════╝
"""

PT = """
ace aco ala ama ano apa ave boa boi bom cal cao ceu cor dom ema eco elo era fel fim
flor foz gel giz ira ita lar lei luz mae mal mar mel mes nau noz oca ode oro paz pia
rei rio rol sal sol som sul tez uva vau voz
alma alva anjo arco asas aura azul bala bela brio bruma caos casa cedo cisne cofre
coral dado deus doce duna elmo fada faro fase fato fera figo fogo gala gato gelo gema
giro gume hera hino iris jade joia lado lago lama leal lince lira lobo lodo lua luar
lume mago mapa mito mola musa nata neon neve nexo nono nuvem onda onix orla ouro ovni
paje pena pira puro raio ramo raro reza rima riso rosa rubi ruga runa sapo seda seta
sina soar solo sopa sutil teia tela tigre toca trevo tufo urso vale vaso vela vento
veu vida vila vime voar vulto zelo zero zinco
abismo alvorada arcano aurora breu celeste cometa crepusculo efemero enigma eterno
fagulha fulgor galaxia limiar miragem nebulosa obsidiana orvalho penumbra quimera
relampago resquicio serafim sereno silhueta sublime tormenta vendaval vertigem
""".split()

EN = """
ace aim air ant arc ash axe bat bay bee bow cat cry dew dim dot dusk elf elm emo era
eve fang fig fin fog fox fur gem gum hex ice imp ink ivy jar jaw jet joy key koi lux
map max neo net nyx oak odd orb ore owl paw pix ray rex rot rue sea sky spy sun urn
vex vow web wit yew zap zed zen zip
apex aqua aura bane bite blur bolt bone byte calm claw coal cold cove crow dark dawn
dead dire doom dove drip dune dust echo envy epic fade fate fawn fear fire flux foam
frog fury gale gaze glow grim hail halo haze hive hope howl hush iris iron jade jinx
king kite lace lake lava leaf lime lion lone loop lore luck luna lure lynx mage mask
mist moon moss moth myth nest nova null onyx opal pale pine pure rage rain rave rift
risk rose ruby rune rust sage salt scar seal shy silk sin snow soft soul star sway
tide toad tomb veil vein vibe vine void volt wave wild wind wing wisp wolf yarn zero
abyss aether cinder crimson eclipse ember enigma ethereal eternal glimmer halcyon
labyrinth lullaby mirage nebula nocturne oblivion phantom quasar requiem reverie
serenity silhouette solstice tempest twilight vertigo wanderer whisper zenith
""".split()


def cor(texto, c=ROSA):
    print(f"{c}{texto}{RESET}")


def perguntar(texto):
    return input(f"{ROSA_CLARO}{texto}{ROSA_FORTE}").strip().lower()


def tela():
    os.system("cls" if os.name == "nt" else "clear")
    cor("=" * 70)
    cor(BANNER, ROSA_FORTE)
    cor(f">> >> Discord: {CONVITE}")
    if GITHUB:
        cor(f">> >> GitHub: {GITHUB}")
    cor(">> >> v1.0\n")
    cor("> 1 ) Checar lista de nomes (nomes.txt)", ROSA_CLARO)
    cor("> 2 ) Gerar nicks em português", ROSA_CLARO)
    cor("> 3 ) Gerar nicks em inglês", ROSA_CLARO)
    cor("> 4 ) Gerar nicks de 3 letras", ROSA_CLARO)
    cor("> 5 ) Gerar nicks de 4 letras", ROSA_CLARO)
    cor("> 0 ) Sair\n", ROSA_CLARO)
    cor("=" * 70)


def aleatorio(tamanho):
    """Letras alternando consoante e vogal, para ficar pronunciável."""
    vogais, consoantes = "aeiouy", "bcdfghjklmnpqrstvwxz"
    inicio = random.randint(0, 1)
    return "".join(random.choice(vogais if (i + inicio) % 2 else consoantes)
                   for i in range(tamanho))


def pedir_quantidade():
    try:
        n = int(perguntar(f"Quantos nicks? (1-{LIMITE}): "))
    except ValueError:
        n = 10
    return max(1, min(n, LIMITE))


def gerar_curtos(tamanho):
    tipo = perguntar("Tipo: (1) português  (2) inglês  (3) letras aleatórias: ")
    n = pedir_quantidade()
    if tipo in ("1", "2"):
        base = sorted({p for p in (PT if tipo == "1" else EN) if len(p) == tamanho})
        return random.sample(base, min(n, len(base)))
    nomes = set()
    while len(nomes) < n:
        nomes.add(aleatorio(tamanho))
    return list(nomes)


def gerar_palavras(lista):
    n = pedir_quantidade()
    base = sorted({p for p in lista if len(p) >= 3})
    return random.sample(base, min(n, len(base)))


def ler_lista():
    pasta = os.path.dirname(os.path.abspath(__file__))
    caminho = os.path.join(pasta, "nomes.txt")
    if not os.path.exists(caminho):
        cor("Crie um arquivo nomes.txt (um nome por linha) na mesma pasta.")
        return []
    with open(caminho, encoding="utf-8") as f:
        nomes = [linha.strip().lower() for linha in f if linha.strip()]
    return nomes[:LIMITE]


def disponivel(nome):
    """True = livre, False = em uso ou recusado, None = não deu para checar."""
    req = urllib.request.Request(
        URL,
        data=json.dumps({"username": nome}).encode(),
        headers={"Content-Type": "application/json", "User-Agent": "Mozilla/5.0"},
    )
    for _ in range(3):
        try:
            with urllib.request.urlopen(req, timeout=10) as r:
                taken = json.load(r).get("taken")
                return None if taken is None else not taken
        except urllib.error.HTTPError as e:
            if e.code == 429:
                try:
                    espera = float(json.load(e).get("retry_after", 30))
                except (ValueError, TypeError):
                    espera = 30
                cor(f"Discord pediu para esperar {espera:.0f}s...", ROSA_ESCURO)
                time.sleep(espera + 1)
                continue
            return False if e.code == 400 else None
        except (urllib.error.URLError, TimeoutError, ValueError):
            return None
    return None


def checar(nomes):
    """Checa em silêncio e só mostra os nicks livres, um a um, assim que acham."""
    livres, erros, inicio = [], 0, time.time()
    cor("Procurando nicks livres...\n", ROSA_CLARO)
    for i, nome in enumerate(nomes):
        if i:
            time.sleep(PAUSA)
        resultado = disponivel(nome)
        if resultado:
            livres.append(nome)
            erros = 0
            cor(f"[LIVRE]  {nome}", ROSA_FORTE)
        elif resultado is False:
            erros = 0
        else:
            erros += 1
            if erros == 3:
                cor("O Discord não está respondendo. Tente mais tarde.", ROSA_CLARO)
                break
    cor(f"\nConcluído em {time.time() - inicio:.0f} segundos")
    if not livres:
        cor("Nenhum nick livre dessa vez. Tente gerar de novo.", ROSA_CLARO)
    return livres


def usar_nome(livres):
    """Copia o nick escolhido e abre o Discord. A troca é feita pelo usuário."""
    if not livres:
        return
    print()
    for i, nome in enumerate(livres, 1):
        cor(f"  {i}) {nome}")
    escolha = perguntar("Qual quer usar? (número ou Enter para pular): ")
    if not escolha.isdecimal() or not 1 <= int(escolha) <= len(livres):
        return
    nome = livres[int(escolha) - 1]
    try:
        subprocess.run("clip", input=nome, text=True, check=True)
        cor(f"\n'{nome}' copiado!", ROSA_FORTE)
        os.startfile("discord://")
    except (OSError, AttributeError, subprocess.CalledProcessError):
        cor(f"\nCopie o nome manualmente: {nome}")
    cor("No Discord: Configurações > Minha conta > Nome de usuário > Editar")
    cor("Cole com Ctrl+V, confirme sua senha e salve.")


def main():
    os.system("")  # ativa as cores no CMD
    while True:
        tela()
        opcao = perguntar("\n>> ")
        if opcao == "0":
            break
        acoes = {
            "1": ler_lista,
            "2": lambda: gerar_palavras(PT),
            "3": lambda: gerar_palavras(EN),
            "4": lambda: gerar_curtos(3),
            "5": lambda: gerar_curtos(4),
        }
        if opcao not in acoes:
            continue
        nomes = acoes[opcao]()
        if nomes:
            print()
            usar_nome(checar(nomes))
        perguntar("\nPressione Enter para voltar ao menu...")
    print(RESET, end="")


if __name__ == "__main__":
    try:
        main()
    except (KeyboardInterrupt, EOFError):
        print(RESET)
