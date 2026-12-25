# Guía para axentes

## Obxectivo do proxecto

Gallaecia Dots é un conxunto de dotfiles e un instalador interactivo para preparar escritorios minimalistas baseados en Arch Linux, Umbriel e Noctalia ou servidores administrados por terminal/SSH. O proxecto ofrece unha base pequena, actualizable e en galego, e permite que cada usuario escolla as aplicacións que quere instalar segundo o modo persistente.

Non é unha distribución nin pretende abstraer o funcionamento de Arch. Os scripts empregan directamente ferramentas como `pacman`, `yay`, `flatpak`, `pipx`, `nmcli`, `systemctl` e `rustup`.

Emprega o galego nos comentarios, mensaxes da interface, documentación e nomes propios novos. Mantén os nomes técnicos, comandos e identificadores na forma que corresponda ao programa ou API utilizada.

## Estrutura do repositorio

- `README.md`: descrición pública, instalación e filosofía do proxecto.
- `install.sh`: bootstrap e punto de entrada. Instala os prerequisitos, clona o repo en `~/.dotfiles`, decide o modo de instalación e delega na base ou nas actualizacións.
- `updates/base.sh`: instalación inicial completa. Debe representar sempre o estado máis recente do proxecto.
- `updates/X_Y_Z.sh`: migracións incrementais para instalacións antigas.
- `updates/X_X_X.sh.example`: plantilla para crear unha migración.
- `.local/share/gallaecia-dots/scripts/modules/`: API Bash pública cargada polo `.bashrc`, con helpers de aplicacións, comandos, ficheiros, rede, interface e o dispatcher `gallaecia`.
- `.local/share/gallaecia-dots/scripts/internal/`: librarías internas de aplicacións, modo e versións. O instalador e os updates cárganas explicitamente; `commands.sh` carga ademais `mode.sh` como dependencia para adaptar comandos e completados, pero non é unha API persoal.
- `.local/share/gallaecia-dots/scripts/internal/mode.sh`: estado e predicados internos para distinguir os modos `desktop` e `server`.
- `.local/share/gallaecia-dots/scripts/system-update.sh`: actualizador interactivo do sistema e dos dotfiles.
- `.local/share/applications/`: overrides mínimos que ocultan do launcher
  utilidades técnicas instaladas como dependencias.
- `.config/bashrc/`: módulos base e espazo de personalización do usuario, cargados por orde numérica.
- `.local/share/gallaecia-dots/bashrc/`: comandos fixos (101–199) instalados nos dous modos. As dependencias multimedia só se instalan no escritorio.
- `optional/.local/share/gallaecia-dots/bashrc/`: comandos Bash opcionais (201–299) que só se instalan coa aplicación correspondente.
- `.local/share/gallaecia-dots/umbriel/gallaecia.toml`: base de Umbriel controlada polo proxecto.
- `.config/umbriel/config.toml`: punto de entrada de Umbriel, controlado por Gallaecia.
- `.config/umbriel/custom.toml`: configuración persoal de Umbriel, creada só cando non existe.
- `.local/share/gallaecia-dots/umbriel/gallaecia-apps.toml`: modelo das aplicacións predeterminadas que actualizan as categorías.
- `.local/share/gallaecia-dots/hypr/gallaecia.lua`: recurso histórico empregado polas migracións da serie 1.x.
- `.config/noctalia/gallaecia.toml`: configuración de Noctalia controlada polo proxecto.
- `.config/noctalia/custom.toml`: configuración persoal, creada só cando non existe.
- `.config/`: outras configuracións base do escritorio.
- `optional/`: configuracións que só se instalan cando se escolle a aplicación correspondente.
- `others/`: ficheiros de sistema para `greetd`, a súa pila PAM e Noctalia Greeter.
- `archinstall/user_configuration.json`: perfil para preparar unha instalación base de Arch.
- `archinstall/server_configuration.json`: perfil headless de Arch con NetworkManager e sen compoñentes gráficos.
- `.wallpapers/`: fondos distribuídos polo proxecto.

## Fluxo de instalación e versións

`install.sh` admite tres fluxos efectivos:

- `install`: executa `updates/base.sh` para unha instalación nova.
- `update`: executa, por orde de versión, as migracións aínda non rexistradas.
- `reinstall`: limpa o estado de versións e volve aplicar a base.

O repositorio de instalación e actualización sincronízase sempre desde a rama
`release`. Non engadas opcións, argumentos nin variables de contorno para
escoller outra rama nos scripts ou no comando `gallaecia`.

O estado gárdase en `~/.local/share/gallaecia-dots/`:

- `versions-instaladas`: unha versión aplicada por liña.
- `version`: última versión aplicada.
- `instalado`: data da última instalación ou actualización.
- `mode`: modo persistente, cunha única liña `desktop` ou `server`.

Nunha instalación nova `base.sh` pregunta o modo antes de modificar o sistema.
`reinstall` conserva o valor actual. A migración `1.4.0` rexistra como
`desktop` todas as instalacións anteriores, porque antes non existía un modo
servidor.

Os nomes `updates/1_0_4.sh` convértense en versións `1.0.4`. O instalador só executa ficheiros co patrón numérico esperado e ordénaos por versión.

Emprega versionado semántico para escoller a seguinte versión:

- Incrementa o parche (`1.0.4` → `1.0.5`) para correccións pequenas que non engaden unha capacidade relevante.
- Incrementa a versión menor (`1.0.4` → `1.1.0`) para grupos amplos de cambios ou funcionalidade nova compatible, como novas integracións e comandos públicos.
- Reserva a versión maior para cambios incompatibles que requiran unha migración ou decisión explícita do usuario.

### Regra fundamental da base e das actualizacións

`updates/base.sh` debe instalar sempre o estado final máis actualizado. Non é unha versión antiga sobre a que se reproducen todas as migracións.

Ao engadir, por exemplo, `updates/1_0_4.sh`:

1. Engade á migración os cambios necesarios para actualizar unha instalación antiga.
2. Integra eses mesmos resultados en `updates/base.sh` e, cando corresponda, nos dotfiles ou módulos fonte.
3. Unha instalación nova debe obter directamente desde a base o mesmo resultado final que unha instalación antiga despois de aplicar a migración.
4. Tras completar a base, o instalador marca `base` e todas as actualizacións dispoñibles como instaladas.

Non obrigues unha instalación nova a reproducir migracións históricas. Evita tamén aplicar un cambio só na migración: iso deixaría as instalacións novas desactualizadas.

As migracións deben poder aplicarse secuencialmente, reutilizar os módulos compartidos e modificar só o necesario. Usa `updates/X_X_X.sh.example` como punto de partida e mantén nela un changelog breve e comprensible.

Todos os updaters `updates/X_Y_Z.sh`, incluída a plantilla
`updates/X_X_X.sh.example`, deben conservar exactamente a mesma estrutura:

1. Constantes, validación e carga de todos os módulos públicos de
   `scripts/modules/` e todas as librarías de `scripts/internal/`, aínda que a
   migración concreta non empregue algunha delas.
2. Unha función pequena por cada instalación, copia ou configuración.
3. `show_changelog()` para o resumo visible.
4. `apply_update()` como orquestrador, comprobando cada función con `if ! funcion; then return 1; fi`.
5. `main()` para confirmar, executar e comunicar o resultado.

Non concentres varias operacións nunha cadea `comando && comando || return 1`. A separación en funcións e os bloques `if` explícitos deben deixar claro que paso fallou e garantir que a versión non se marque cando quede unha acción incompleta.

`install.sh` e as cabeceiras dos updates deben manter sempre o mesmo estándar
despois de que o repo estea dispoñible: declarar `MODULES_DIR` e `INTERNAL_DIR`,
comprobar que se poden ler `apps.sh`, `commands.sh`, `files.sh`,
`gallaecia.sh`, `network.sh` e `ui.sh` dentro de módulos, comprobar tamén
`apps.sh`, `mode.sh` e `versions.sh` dentro de internal, e facer `source`
explícito dos nove ficheiros con cadanseu comentario de ShellCheck. Esta regra
aplícase a `install.sh`, `base.sh`, á plantilla e a todas as migracións,
incluídas as históricas. Non retires unha carga por non ser necesaria nese
momento; a dispoñibilidade uniforme de todos os helpers é intencionada.

### Modos de escritorio e servidor

- `REQUIRED_PACKAGES` contén só paquetes comúns aos dous modos e
  `REQUIRED_DESKTOP_PACKAGES` os extras obrigatorios do escritorio. Os paquetes
  opcionais de servidor pertencen ás súas categorías.
- Usa `is_desktop` e `is_server` de `internal/mode.sh`; 0 significa que o
  predicado coincide e 1 que non coincide. Un modo ausente ou inválido debe
  deter o fluxo en lugar de asumir un valor.
- O modo servidor non instala nin copia Umbriel, Noctalia, greetd, PAM de
  greetd, GNOME Keyring, Flatpak, Rust, Python/pipx, multimedia, temas, fondos,
  MIME, portais nin directorios XDG de escritorio.
- NetworkManager e nftables son comúns e habilítanse sen `--now`. OpenSSH é
  opcional na categoría Rede dos dous modos; ao escollelo habilítase
  `sshd.service` tamén sen `--now`.
- Gallaecia non substitúe `/etc/nftables.conf`; a configuración predeterminada
  permanece permisiva e o usuario pode definir as súas regras despois.
- Desde `1.4.0`, `show_changelog` e `apply_update` deben mostrar e executar só
  operacións aplicables ao modo. Un update exclusivo doutro modo debe rematar
  con éxito sen pedir unha confirmación innecesaria para poder rexistrarse.
- `system-update.sh` decide os bloques de paquetes pola presenza do comando ou
  xestor correspondente, non polo modo: se Rust, Flatpak, Yazi ou pipx están
  instalados, ofrece actualizalos tanto no escritorio coma no servidor.

## Separación entre base e personalización

Respecta a propiedade de cada ficheiro:

- A base actualizable vive principalmente en `~/.local/share/gallaecia-dots`.
- `merge_path` copia unha árbore sen borrar o destino e úsase onde pode existir estado que se debe conservar.
- `replace_path` elimina e substitúe unha árbore completa.
- `replace_file` substitúe un ficheiro concreto.
- Os ficheiros fóra de `~/.local/share/gallaecia-dots` considéranse editables
  polo usuario salvo que estean declarados como controlados polo proxecto, como
  `gallaecia.toml`. Nas migracións modifica só as liñas ou propiedades
  necesarias e conserva o resto do contido en lugar de substituír o ficheiro.
- `gallaecia.toml` está controlado polo proxecto; `custom.toml` non se debe sobrescribir se xa existe.
- `~/.config/umbriel/config.toml` está controlado polo proxecto. Carga a base e
  `gallaecia-apps.toml` desde `~/.local/share/gallaecia-dots/umbriel/`,
  seguidos da paleta `noctalia.toml` e dos axustes persoais `custom.toml`.
  As categorías escriben as aplicacións en `gallaecia-apps.toml`.
- `.bashrc` está controlado polo proxecto. A personalización do usuario debe ir en ficheiros `~/.config/bashrc/NNN-nome`.
- Os ficheiros xa existentes en `~/.config/bashrc/` considéranse personalización do usuario. Non os substitúas nunha migración: mesmo os módulos creados inicialmente por Gallaecia poden ter cambios persoais.
- Os Bashrc opcionais de `~/.local/share/gallaecia-dots/bashrc/` pertencen á aplicación correspondente. Actualízaos só cando esa aplicación estea instalada ou seleccionada.

Antes de cambiar unha operación de copia, comproba se o destino está pensado para ser controlado por Gallaecia ou para conservar cambios do usuario. Non substitúas unha operación `merge_path` por `replace_path` sen unha razón explícita.

## Aplicacións

Cada categoría defínese nunha función `install-category-<categoría>()` de
`scripts/internal/apps.sh`. A propia función contén as súas entradas neste
formato:

```text
tipo|Nome visible|paquetes|comando
```

Os tipos admitidos son:

- `pkg`: paquete de Pacman ou AUR instalado con `yay`.
- `flatpak`: identificador de Flathub.
- `pipx`: paquete Python instalado con `pipx`.

O campo de paquetes pode conter varios nomes separados por espazos. O comando
úsase nas categorías que actualizan as aplicacións de Umbriel. Os ficheiros `.desktop` e os MIME
decláranse explicitamente no `case` de cada aplicación dentro da mesma función.

Antes do selector, todas as categorías separan as variantes completas xa
instaladas e móstranas baixo `Xa instaladas:`. Unha variante con varios paquetes
só se considera instalada cando están todos presentes co xestor declarado; as
variantes incompletas seguen dispoñibles para instalar. As xa instaladas
ocúltanse do selector de novas aplicacións, pero únense ás novas para a elección
predeterminada posterior. As categorías principais esixen polo menos unha
selección ou variante xa instalada cando `base.sh` as chama con `--required`;
desde `gallaecia install-category` todas poden cancelarse. Cada función
selecciona, instala e configura as súas aplicacións antes de retornar: non hai
colas nin contexto global entre categorías. Ao engadir unha aplicación:

- Engade a entrada e todo o seu comportamento á función da categoría. Prefire
  un `case` explícito por aplicación para Umbriel e MIME, mesmo cando varias
  aplicacións repitan as mesmas asociacións.
- Instala a selección mediante os modos directos `yay-install --packages`,
  `flatpak-install --packages` e `pipx-install --packages`.
- Instala configuración opcional só se a aplicación foi escollida.
- Nas categorías homoxéneas, para fusionar MIME aplica primeiro as aplicacións
  secundarias e por último a predeterminada: así os tipos exclusivos quedan coa
  súa aplicación e os compartidos quedan asignados á predeterminada.
- Nas categorías heteroxéneas non pidas unha predeterminada común. Aplica os
  MIME de cada app na orde estable das entradas; se existe unha coincidencia,
  a última regra aplicada queda como valor inicial e o usuario pode cambiala.
- Cando unha categoría homoxénea actualiza MIME e Umbriel, usa unha única
  elección predeterminada para ambos. Actualiza a variable da categoría no
  TOML de aplicacións.
- Yazi usa `yazi.desktop` para `inode/directory` e o comando literal
  `$TERMINAL -e yazi` en Umbriel.
- `updates/base.sh` chama directamente as funcións de categoría. O menú de
  `gallaecia install-category` declara manualmente só as categorías do modo
  actual e chama as funcións da versión instalada sen `--required`, repetindo o
  menú ata Esc. Non admite unha categoría como argumento nin sincroniza o repo:
  as novas categorías e aplicacións só aparecen despois da súa actualización.
- As categorías de servidor son Editor, Administración, Ficheiros,
  Despregamento e Rede. Editor é obrigatoria na base; as demais son opcionais.
  Non deben modificar MIME, Umbriel nin configuracións gráficas.
- Conserva a orde intencionada das opcións; a primeira adoita ser a recomendada.
- Actualiza no mesmo cambio a lista de categorías e aplicacións do
  `README.md`, indicando o xestor e os identificadores reais dos paquetes.

## Rede e NetworkManager

Noctalia é a interface para as operacións diarias que xa ofrece, como Wi-Fi,
estado e activación de VPN. `scripts/modules/network.sh` completa unicamente a
administración de perfís que non está dispoñible na interface.

- Emprega `nmcli` e identifica internamente as conexións por UUID. Os nomes son
  só etiquetas visibles e poden estar repetidos.
- Non engadas wrappers que dupliquen unha operación xa resolta por Noctalia sen
  unha vantaxe concreta.
- Non imprimas contrasinais, claves privadas nin o contido completo dun perfil.
- Importar un protocolo require o plugin correspondente de NetworkManager. A
  base garante NetworkManager e OpenVPN; outros plugins son opcionais.
- Para iniciar automaticamente unha VPN clásica usa o seu UUID en
  `connection.secondaries` da conexión base. NetworkManager non implementa
  `connection.autoconnect` para perfís VPN.
- Eliminar perfís ou sobrescribir unha exportación require confirmación
  explícita. Cancelar non debe modificar NetworkManager nin os ficheiros.
- Mantén no README todos os comandos públicos deste módulo e explica cales
  limitacións pertencen a NetworkManager, como a exportación de WireGuard.

## Convencións de Bash

- Prioriza código explícito, lineal e fácil de modificar a man sobre
  abstraccións moi optimizadas. É aceptable repetir bloques pequenos, `case` ou
  chamadas cando iso permite ver nun único lugar todo o comportamento dunha
  categoría ou fluxo.
- Non extraías helpers xenéricos só para reducir duplicación. Faino cando
  eliminen unha cantidade importante de código sen ocultar que función se chama,
  que estado recibe, que ficheiros modifica nin que casos atende.
- Prefire unha función clara por responsabilidade ou categoría fronte a un
  orquestrador que dependa de contexto global, colas, variables preparadas por
  fases anteriores ou múltiples táboas indirectas. A persoa que edite o script
  debe poder seguir o fluxo de arriba abaixo sen saltar repetidamente entre
  funcións.
- Se hai que escoller entre unha implementación algo máis longa e outra máis
  compacta pero difícil de entender, escolle a máis explícita. Neste proxecto a
  facilidade de revisión e ampliación é máis importante ca minimizar liñas ou
  eliminar toda duplicación.
- Usa Bash e conserva os shebangs existentes.
- Nas funcións internas e variables locais usa `snake_case`; reserva maiúsculas para constantes e arrays globais de configuración. Os comandos públicos cargados no Bashrc poden usar nomes con guión, como `git-branch-delete`. As funcións internas `install-category-*` son a excepción intencionada: o seu nome común fai visible que son os puntos de entrada das categorías.
- Declara variables de función con `local`.
- Cita as expansións de variables e rutas salvo cando a separación en palabras sexa deliberada, como no campo de paquetes das entradas de aplicacións.
- Os scripts principais usan `set -u` e `set -o pipefail`. Non introduzas `set -e` sen revisar todo o control explícito de erros.
- Escribe as condicións e validacións con bloques explícitos `if ...; then ...; fi`. Non uses construcións como `[ condición ] || { ...; }` para simular un `if`; son máis difíciles de ler. Pódese conservar `comando || return` ou `comando && seguinte_comando` cando sexa unha propagación curta e directa.
- Ten en conta que `fail` imprime a mensaxe e remata o proceso con código 1.
- Reutiliza `has_command`, `has_package`, `replace_file`,
  `replace_path`, `merge_path` e os wrappers de `gum` antes de crear
  alternativas.
- Engade `# shellcheck source=/dev/null` nas cargas dinámicas cando corresponda.
- Engade comentarios antes de cada función e alias. Nas funcións triviais chega
  con explicar o propósito; nas que reciben estado, modifican globais, teñen
  varios `case` ou forman parte dun fluxo, documenta tamén entradas, saída,
  efectos laterais, relación coa fase anterior/seguinte e por que unhas
  categorías ou casos aparecen e outros non.
- Comenta tamén regex, formatos especiais, expansións de parámetros, separación mediante NUL ou tabuladores e calquera bloque que non resulte evidente nunha primeira lectura. Non describas liña por liña o código trivial.

### Formato dos módulos e comandos Bash

Mantén o mesmo formato nos módulos compartidos e nos Bashrc:

- Se un ficheiro expón varios comandos, centraliza os textos nunha función
  privada `_nome_help()` e fai que cada comando chame a súa sección. Mantén un
  `case` completo e específico por comando: non agrupes axudas con patróns como
  `comando-a|comando-b)` nin xeres descricións xenéricas segundo `$1`.
- Mantén en inglés os nomes dos comandos públicos; as axudas, descricións,
  mensaxes e inputs continúan en galego.
- Todos os comandos públicos deben procesar opcións cun `while (($#)); do` e un `case "$1" in`, mesmo cando inicialmente só admitan `-h|--help` e `--`. A estrutura uniforme facilita engadir opcións no futuro.
- `-h|--help` debe usar sempre o mesmo formato, con seccións en maiúsculas e
  nesta orde: `USO`, `DESCRICIÓN`, `PARÁMETROS` cando existan, `OPCIÓNS`,
  `CONTROIS` cando a interacción teña teclas non evidentes, `RESULTADO`,
  `EXEMPLOS` e `COMANDO ORIXINAL` cando exista passthrough.
- En `USO`, escribe os nomes substituíbles en maiúsculas. Usa `VALOR` para un
  parámetro obrigatorio, `[VALOR]` para un opcional, `VALOR...` para un
  repetible e `[-- ARGUMENTOS DE COMANDO]` para o passthrough.
- `DESCRICIÓN` debe explicar brevemente o propósito e o comportamento
  relevante do wrapper. `PARÁMETROS` e `OPCIÓNS` deben listar cada elemento
  nunha liña propia cunha explicación clara, sen mesturar os argumentos do
  wrapper cos do comando orixinal.
- `RESULTADO` debe indicar que produce ou modifica a función e os códigos de
  saída relevantes. `EXEMPLOS` debe incluír polo menos un uso habitual e outro
  coas opcións máis útiles cando corresponda.
- `CONTROIS` debe explicar as teclas necesarias para navegar, marcar e
  confirmar cando non sexan evidentes, especialmente nos selectores múltiples.
- `COMANDO ORIXINAL` debe explicar a que comando se reenvía o situado despois
  de `--` e mostrar como consultar a súa axuda cando realmente funcione.
- `--` remata as opcións do wrapper. Garda todo o posterior nun array local, normalmente `original_args=("$@")`, e reenvíao ao comando orixinal. Así `wrapper -- --help` mostra a axuda do programa real.
- Se o helper combina varios comandos ou non pode reenviar argumentos de forma coherente, non inventes passthrough. Documenta esta limitación na súa axuda e ofrece só opcións propias útiles, como `--dry-run`.
- As opcións descoñecidas antes de `--` deben producir unha mensaxe clara que indique como consultar `--help`.
- Reutiliza `--url URL` para enderezos remotos e `--destination RUTA` para a
  ruta ou referencia de saída, tamén cando sexa un directorio. Usa
  `--origin RUTA` para a entrada dunha operación local, `--registry REXISTRO`
  para rexistros de contedores, `--query CONSULTA` para textos de busca e
  `--command COMANDO` cando se pide o nome dun executable. Non uses `--origin`
  para a URL dun clon: Git reserva esa opción para cambiar o nome do remoto
  creado.
- Os comandos operativos completan con Gum os datos omitidos sempre que exista
  unha elección útil: selector de ficheiro ou directorio para unha orixe,
  selector de recursos para coleccións e input para texto ou destinos novos.
  As opcións explícitas permiten saltar cada paso interactivo. Non forces unha
  TUI en predicados, helpers de estilo nin composición de comandos que require
  necesariamente os seus argumentos.
- Cada módulo público e Bashrc opcional mantén ao final o seu bloque de
  completado, cun dispatcher privado `_nome_completion` e, cando fagan falta,
  helpers co mesmo prefixo. Rexistra con `complete -F` os comandos que lle
  pertencen só cando `[[ $- == *i* ]]`. Mantén as opcións sincronizadas co
  parser e coa axuda do mesmo ficheiro. Usa `mapfile` para conservar espazos,
  `compopt -o filenames` para rutas e devolve o completado predeterminado
  despois de `--`. Os Bashrc opcionais non deben rexistrar completados desde
  outro módulo: a súa ausencia debe retirar tamén as súas suxestións.
- Prefire repetir un parser curto dentro de cada comando antes que ocultar o fluxo en helpers xenéricos difíciles de seguir. Extrae funcións privadas cando aforren unha cantidade importante de código e sigan sendo evidentes, como os selectores compartidos de contedores ou imaxes.
- Mantén os helpers específicos no ficheiro da aplicación que os utiliza. Non movas lóxica exclusiva de Git, Docker, yt-dlp ou SpotDL a módulos globais.
- Os módulos internos de aplicacións, modo e versións deben advertir claramente que
  non son unha API para comandos personalizados. Os helpers reutilizables son
  os de aplicacións, interface, ficheiros, comandos e rede.
- Conserva en `scripts/modules/` só helpers públicos seguros para cargar en cada shell. As librarías exclusivas do instalador deben vivir en `scripts/internal/` e cargarse explicitamente desde `~/.dotfiles`; `mode.sh` é a excepción que tamén carga `commands.sh` para consultar o modo sen duplicar o predicado.
- O módulo público `gallaecia.sh` expón só a función `gallaecia`; os seus
  helpers comezan por `_gallaecia_`. Calquera carga de `scripts/internal/`
  iniciada desde ese comando debe facerse nun subshell para non deixar
  funcións, arrays nin variables internas na terminal do usuario.
- En modo servidor `gallaecia wallpaper-add` e `run-terminal-as` non se
  suxiren no completado e deben devolver un erro claro se se invocan. Os seus
  recursos e executables auxiliares non se instalan na base do servidor.
- Ao engadir, retirar ou renomear un comando, función ou alias público,
  actualiza no mesmo cambio a referencia do `README.md`. Indica tamén a
  aplicación e categoría necesarias cando o comando pertenza a un Bashrc
  opcional.

### Documentación pública

O `README.md` funciona tamén como referencia de uso e debe manter sempre:

- Un índice sincronizado con todos os seus apartados e subapartados.
- A lista completa das categorías e aplicacións de
  `scripts/internal/apps.sh`, co
  xestor e os identificadores de paquete correspondentes.
- A lista completa de comandos, funcións e alias públicos dos módulos e dos
  Bashrc opcionais, cunha descrición breve e a súa dispoñibilidade.
- As guías de actualización, fondos e personalización aliñadas co
  comportamento real da configuración e dos scripts.

Revisa estas catro partes no mesmo cambio sempre que se modifiquen os
encabezados do README, a selección de aplicacións, a API pública, os comandos
opcionais ou os fluxos de uso documentados.

### Operacións interactivas e destrutivas

- Usa os wrappers de `gum` para inputs, seleccións, filtros, mensaxes e confirmacións.
- Despois de seleccionar recursos para borrar, pide sempre unha confirmación Si/No antes de executar a operación.
- Usa unha segunda confirmación cando a acción sexa forzada ou poida eliminar datos importantes, por exemplo volumes, commits non integrados ou contedores activos.
- Cancelar unha selección ou confirmación debe saír sen executar a acción destrutiva.
- Nos desinstaladores de aplicacións, conserva a limpeza proporcionada polo
  propio xestor e limita os efectos colaterais: Yay usa `-Rns` e só limpa a
  caché global cunha opción explícita; Flatpak limpa os runtimes sen uso e pide
  unha segunda confirmación para `--delete-data`; Pipx deixa que `uninstall`
  retire o contorno e os accesos da aplicación sen purgar recursos globais.

## Interface e idioma

A interface interactiva está centralizada en `modules/ui.sh` e usa `gum`. Emprega os wrappers `style`, `info`, `title`, `warning`, `success`, `fail`, `confirm`, `choose`, `input`, `filter` e `textarea` para conservar o estilo e as cores xeradas por Noctalia.

- Os wrappers públicos de UI usan nomes curtos sen o prefixo `gum_`. Conserva
  `select_file`, `textarea` e `combine` en lugar de `file`, `write` e `join`
  para non ocultar os comandos homónimos do sistema. Os antigos nomes `gum_*`
  son wrappers obsoletos de compatibilidade para a serie 1.x: non os empregues
  en código novo nin lles rexistres autocompletado.

- O espazado visual pertence aos wrappers de UI. `title` separa a sección anterior e posterior; `confirm`, `choose`, `input` e `textarea` engaden sempre unha liña baleira antes da interacción. `filter` non engade padding porque ocupa a pantalla completa.
- Implementa ese espazado co `--padding` de Gum, non con `echo`: o padding
  forma parte da interface e Gum elimínao ao pechala, mentres que un `echo`
  deixa liñas baleiras permanentes. Non engadas un `echo` antes destes helpers
  só para crear espazo.
- `choose`, `input`, `filter`, `textarea`, `select_file` e
  `select_folder` expoñen `--header TEXTO` como opción propia. Nos consumidores,
  sitúa esta opción antes de `--` e deixa despois de `--` unicamente os
  argumentos reenviados ao subcomando orixinal de Gum.
- Define as cores de Gum mediante roles semánticos xenéricos compartidos por
  todos os wrappers, non con variables específicas para cada subcomando. Se
  engades un rol novo en `ui.sh`, expórtao tamén en
  `noctalia/ui-colors.sh.template` e reutilízao en todos os controis
  equivalentes.
- Mantén sen fondo os títulos, mensaxes, listas, cabeceiras, seleccións e demais
  controis non editables. Indica o foco das listas cunha frecha `›` e as
  seleccións múltiples con `●` e `○`; reserva o fondo para as zonas editables
  de `input` e `textarea` e para os botóns de `confirm`.
- Usa a cor de acento de `title` en todas as cabeceiras, amarelo ANSI para
  `warning` e ningún padding propio en `info`, `warning`, `error`, `success` e
  `fail`. O espazado de sección pertence a `title` e o dos controis aos seus
  wrappers interactivos.

Escribe en galego as mensaxes novas e revisa a ortografía antes de rematar. Conserva a orde de idiomas do sistema:

```text
Galego -> Español -> Inglés
```

Non codifiques cores novas directamente nun fluxo se poden formar parte do módulo de UI ou do template de Noctalia.

## Configuración do escritorio

- Umbriel está configurado mediante TOML. A base compartida vive en
  `.local/share/gallaecia-dots/umbriel/gallaecia.toml` e o ficheiro persoal
  `~/.config/umbriel/custom.toml` cárgase ao final para poder sobrescribir
  os axustes da base e da paleta.
- Noctalia é a peza central da barra, launcher, portapapeis, capturas, multimedia, fondo e actualizacións.
- As paletas dinámicas de `gum` xéranse con `.local/share/gallaecia-dots/noctalia/ui-colors.sh.template`.
- En `[theme.templates]` de Noctalia conserva só os templates estruturais do
  núcleo e os das aplicacións ofrecidas nas categorías de `internal/apps.sh`.
  Non habilites templates de programas que Gallaecia non instala nin permite
  seleccionar.
- As configuracións opcionais de terminais, Yazi, SpotDL e yt-dlp deben permanecer dentro de `optional/` mentres dependan da selección do usuario.
- `~/.config/code-flags.conf` é unha configuración opcional controlada por
  Gallaecia para VS Code. Instálaa só cando VS Code estea seleccionado ou xa
  instalado e mantén nela `--password-store=gnome-libsecret` para usar GNOME
  Keyring mediante Secret Service.
- `~/.config/electron-flags.conf` é unha configuración controlada por Gallaecia
  para todas as aplicacións que usan os wrappers `electronXX` de Arch.
  Instálaa sempre desde a base e mantén nela
  `--password-store=gnome-libsecret`, porque Electron non detecta
  automaticamente GNOME Keyring cando o escritorio é Umbriel. As aplicacións
  que non usan eses wrappers poden requirir o seu propio ficheiro de flags.
- Conserva os nomes galegos dos directorios XDG e calquera ruta que dependa deles.
- Os directorios XDG persoais, fondos, MIME e configuracións gráficas créanse
  exclusivamente no modo escritorio.
- `others/pam/greetd` é o template controlado para `/etc/pam.d/greetd`.
  Conserva a pila predeterminada de Arch e as dúas regras
  `pam_gnome_keyring.so`; calquera cambio debe revisarse como configuración de
  autenticación sensible.
- Non habilites nin inicies directamente `gnome-keyring-daemon.service` desde
  Gallaecia. O paquete de Arch habilita globalmente o seu socket e PAM entrega
  o contrasinal no login; habilitar tamén o servizo no usuario pode facer que
  enumere os chaveiros antes de crear `Login` no primeiro acceso. As migracións
  poden deshabilitar o servizo sen detelo para retirar symlinks antigos. Unha
  migración correctiva pode reiniciar puntualmente o daemon, sen habilitalo,
  cando sexa necesario rexenerar `login.keyring`.
- Os overrides de `.local/share/applications/` deben conservar exactamente o
  nome do `.desktop` de `/usr/share/applications/` e conter só `[Desktop Entry]`,
  `Type`, `Name` e `Hidden=true`, o mínimo que valida freedesktop. Instálaos
  mediante unha fusión que non elimine outros overrides persoais.
- Mantén dous perfís de Archinstall: `user_configuration.json` para escritorio
  e `server_configuration.json` para servidor. Ambos usan NetworkManager e non
  configuran UFW; o perfil servidor non activa audio, Bluetooth, impresión,
  fontes, multilib nin outros compoñentes gráficos.

## Comprobacións seguras

Non hai unha suite automatizada de probas. Fai comprobacións estáticas proporcionais aos ficheiros modificados:

```bash
bash -n install.sh updates/*.sh \
  .local/share/gallaecia-dots/scripts/*.sh \
  .local/share/gallaecia-dots/scripts/modules/*.sh \
  .local/share/gallaecia-dots/scripts/internal/*.sh \
  .local/share/gallaecia-dots/umbriel/install.sh \
  .bashrc .config/bashrc/* \
  .local/share/gallaecia-dots/bashrc/* \
  optional/.local/share/gallaecia-dots/bashrc/*
```

Se ShellCheck está instalado, execútao sobre os scripts Bash modificados. Valida tamén segundo o formato:

- TOML cun parser TOML. Co binario dispoñible, comproba a configuración de
  Umbriel con `umbriel config validate`.
- JSON cun parser JSON.
- Lua con `luac -p` cando estea dispoñible.

Revisa ademais con `git diff --check` que non se introducisen erros de espazos.

Non executes como proba `install.sh`, `updates/base.sh`, unha migración real nin `system-update.sh` no equipo de traballo. Estes scripts poden instalar paquetes, borrar ou substituír configuracións, modificar `/etc`, habilitar servizos e reiniciar o sistema. Se unha proba de integración fose imprescindible, require un contorno Arch illado e autorización explícita.

## Revisión antes de rematar

Antes de entregar un cambio:

1. Comproba se afecta tanto á instalación nova como ás existentes.
2. Se creaches unha migración, confirma que o resultado tamén está integrado na base actualizada.
3. Verifica que non se sobrescribe personalización ou estado do usuario por accidente.
4. Revisa paquetes, comandos, ficheiros `.desktop`, asociacións MIME e variables de sesión relacionadas.
5. Executa as validacións estáticas aplicables.
6. Actualiza o `README.md` cando cambie o comportamento visible, os requisitos, as categorías ou o proceso de instalación.
7. Se se crea ou modifica unha regra de estilo, formato ou estrutura, actualiza
   `AGENTS.md` no mesmo cambio para mantelo como fonte de verdade.
8. Resume que se cambiou, como se validou e que non se puido probar de forma segura.
