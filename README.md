![Lume das Marés • Guia de campo • Versão 1.6](guia/capa.png)

<h1 align="center">Lume das Marés · 1.6</h1>

<p align="center"><strong>RPG de exploração e sobrevivência em pixel art</strong><br>1 ou 2 jogadores no mesmo PC · Windows x64 · Português brasileiro · Godot 4.8</p>

<p align="center">
<a href="https://github.com/marmitero/projeto-lume/archive/refs/heads/windows-1.6.zip"><strong>⬇ Baixar o jogo para Windows</strong></a>　　
<a href="https://github.com/marmitero/projeto-lume/archive/refs/heads/godot-1.6.zip"><strong>⬇ Baixar o projeto Godot</strong></a>
</p>

<p align="center"><a href="#colossos">Seis novos colossos</a>　·　<a href="#ecos">Como convocar ecos</a>　·　<a href="#bestiario">79 criaturas</a>　·　<a href="#comandos">Controle com um analógico</a></p>

> “A luz apagou e os barcos perderam a costa.”<br>
> — Pergaminho da Praia do Farol

A primeira árvore da praia dá madeira suficiente para uma bancada. A partir daí, você decide se vai cavar ao norte em busca de cobre, atravessar a enseada com uma ponte ou seguir o eco da primeira criatura. **Nove guardiões protegem os selos que reacendem o farol.** A última batalha acontece no Abismo Violeta, mas você pode continuar morando, pescando e construindo no mesmo mundo.

![A praia, o farol e a primeira enseada](guia/telas/praia.png)

<a id="novidades"></a>

## Novidades da expedição

| Versão | O que mudou | Prévia |
|---|---|---|
| **1.6 · Colossos da Maré** | Seis duelos opcionais chegaram às arenas. Mire com o analógico esquerdo e use a casa destacada à sua frente. | [Ver os seis colossos em combate](guia/combate/Lume-1.6-Colossos.mp4) |
| **1.5 · Bestiário e Ecos** | As nove regiões ganharam 51 inimigos com comportamentos próprios. Os nove guardiões receberam novos ataques e os pergaminhos passaram a oferecer 13 duelos extras. | [Ver os combates da 1.5](guia/combate/Lume-1.5-Combate.mp4) |

As duas etapas estão incluídas na 1.6. Quem já conquistou selos pode voltar aos pergaminhos dessas regiões com o mesmo personagem.

<a id="indice"></a>

## Guia de campo

| Primeira partida | Mundo e criaturas | Oficina e sobrevivência |
|---|---|---|
| [Novidades da expedição](#novidades) | [19 ecos opcionais](#ecos) | [Seis colossos](#colossos) |
| [Instalação e coop local](#jogar) | [Atlas das nove regiões](#atlas) | [Armas e ferramentas](#arsenal) |
| [Primeiro abrigo](#inicio) | [Bestiário ilustrado](#bestiario) | [Equipamentos e aliados](#equipar) |
| [Onze origens](#origens) | [Guardiões e estratégias](#guardioes) | [Materiais e estações](#oficina) |
| [Talentos e atributos](#talentos) | [Correio, ruínas e tesouros](#missoes) | [Fundição e forja](#forja) |
| [Controles](#comandos) | [Mercadora](#loja) | [Cultivo, pesca e cozinha](#comida) |
| [Salvamentos e projeto](#projeto) | [Luz, portais e mapas](#luz) | [Energia e automação](#energia) |

<a id="jogar"></a>

## Jogar em casa

1. [Baixe a edição Windows x64](https://github.com/marmitero/projeto-lume/archive/refs/heads/windows-1.6.zip) e extraia a pasta inteira. Abra **jogar.bat**. Na primeira vez, o atalho descompacta o motor automaticamente. Mantenha a pasta `motor` junto do arquivo `Lume.pck`.
2. Selecione **Jogar** e o modo de entrada. Crie um mundo ou escolha um existente. O nome, a dificuldade e a semente pertencem ao mundo.
3. Escolha ou crie um personagem. Na dupla, confirme primeiro J1 e depois J2. Cada pessoa usa um perfil diferente.

| Modo | J1 | J2 |
|---|---|---|
| Solo | Teclado e mouse ou controle | — |
| Dupla mista | Teclado e mouse | Primeiro controle |
| Dupla com controles | Primeiro controle | Segundo controle |

![Dois personagens em tela dividida com barras de acesso independentes](guia/telas/dupla.png)

A dupla compartilha o mapa descoberto, a base, os baús e os selos. Cada lado da tela tem sua câmera, mira, barra de acesso, mochila e marcador. Abrir a mochila pausa o mundo em solo. Em dupla, seu parceiro pode defender a base enquanto você fabrica. Use a pausa geral se os dois precisarem parar.

| Dificuldade | Vida dos inimigos¹ | Dano recebido² | Ao cair |
|---|---|---|---|
| Tranquilo | 74% | 60% | Mantém a mochila. A fome avança mais devagar. |
| Normal | 100% | 100% | Volte à lápide para recuperar os materiais deixados. |
| Tempestade | 132% | 145% | Mesma regra da lápide, com inimigos mais resistentes. |
| Criativo | 100% | 0% | Territórios abertos e fabricação sem custo de materiais. |

¹ Ao surgir com dois jogadores, o inimigo recebe mais 42% de vida sobre o valor do modo.<br>
² Multiplicador aplicado antes da mitigação por armadura e Ofício.

<a id="inicio"></a>

## Do primeiro tronco à primeira barra

1. **Comece de mãos livres.** Selecione um espaço vazio da barra e bata em uma árvore. Você recebe quatro madeiras e uma semente. Na mochila, o ícone de mão libera o atalho sem descartar o item.
2. **Faça a bancada.** Abra a mochila com **Tab / Y**. Use as quatro madeiras no painel de fabricação, selecione a bancada na barra e coloque-a no chão livre. Corte outra árvore para fazer uma picareta e tochas.
3. **Procure as pedras brilhantes ao norte do farol.** Cada veio rende duas pedras e dois minérios da região. Colete também pedra comum para montar as estações.
4. **Construa a fornalha e a bigorna.** Funda quatro minérios de cobre em duas barras. Leve as barras e uma madeira à bigorna para subir um nível da picareta. Se começou como Mineira, sua picareta já é de cobre.
5. **Siga o Eco.** Leve comida, pontes e luz. A Pinça de Coral fica a aproximadamente 65 casas do centro. Uma bússola ajuda a encontrar a arena.

![Mochila aberta com fabricação, equipamentos e barra de acesso](guia/telas/mochila.png)

[↑ Índice](#indice)

<a id="origens"></a>

## Onze maneiras de começar

![Exemplos de aparência das onze origens](guia/viajantes.png)

A origem determina o kit e o bônus inicial. Qualquer personagem pode aprender a pescar, usar magia e se especializar em outras habilidades. Os retratos são combinações de exemplo. Corpo, pele, cabelo, cor do cabelo, olhos, camisa e calça são escolhas livres.

| Retrato | Origem | Vantagem inicial | Na mochila |
|---|---|---|---|
| <img src="guia/origens/0.png" width="52" alt="Batedor"> | **Batedor** | +3 Corrida | <img src="guia/icones/lamp.png" width="30" alt="Lanterna"> <img src="guia/icones/meat.png" width="30" alt="Ração de viagem"><br>Lanterna e 3 rações de viagem |
| <img src="guia/origens/1.png" width="52" alt="Mineira"> | **Mineira** | +3 Mineração | <img src="guia/icones/pick.png" width="30" alt="Picareta"> <img src="guia/icones/meat.png" width="30" alt="Ração de viagem"><br>Picareta de cobre e 3 rações de viagem |
| <img src="guia/origens/2.png" width="52" alt="Corsário"> | **Corsário** | +3 Espada | <img src="guia/icones/sword.png" width="30" alt="Espada"> <img src="guia/icones/meat.png" width="30" alt="Ração de viagem"><br>Espada de cobre e 3 rações de viagem |
| <img src="guia/origens/3.png" width="52" alt="Chef"> | **Chef** | +3 Cozinha | <img src="guia/icones/pot.png" width="30" alt="Caldeirão"> <img src="guia/icones/shroom.png" width="30" alt="Cogumelo"><br>Caldeirão e 8 cogumelos |
| <img src="guia/origens/4.png" width="52" alt="Agricultora"> | **Agricultora** | +3 Cultivo | <img src="guia/icones/hoe.png" width="30" alt="Enxada"> <img src="guia/icones/can.png" width="30" alt="Regador"><br>Enxada e regador cheio |
| <img src="guia/origens/5.png" width="52" alt="Pescador"> | **Pescador** | +3 Pesca | <img src="guia/icones/rod.png" width="30" alt="Vara"> <img src="guia/icones/meat.png" width="30" alt="Ração de viagem"><br>Vara e 3 rações de viagem |
| <img src="guia/origens/6.png" width="52" alt="Arqueira"> | **Arqueira** | +3 Arco | <img src="guia/icones/bow.png" width="30" alt="Arco"> <img src="guia/icones/meat.png" width="30" alt="Ração de viagem"><br>Arco e 3 rações de viagem |
| <img src="guia/origens/7.png" width="52" alt="Mística"> | **Mística** | +3 Magia | <img src="guia/icones/staff.png" width="30" alt="Cajado"> <img src="guia/icones/meat.png" width="30" alt="Ração de viagem"><br>Cajado e 3 rações de viagem |
| <img src="guia/origens/8.png" width="52" alt="Domador"> | **Domador** | +3 Vínculo | <img src="guia/icones/staff.png" width="30" alt="Cetro"> <img src="guia/icones/book.png" width="30" alt="Grimório"><br>Cetro e grimório |
| <img src="guia/origens/9.png" width="52" alt="Demolidor"> | **Demolidor** | +3 Explosivos | <img src="guia/icones/bomb.png" width="30" alt="Bomba"> <img src="guia/icones/bomb.png" width="30" alt="Granada"><br>10 bombas e 10 granadas |
| <img src="guia/origens/10.png" width="52" alt="Nômade"> | **Nômade** | Sem bônus | <img src="guia/icones/hand.png" width="30" alt="Mãos livres"><br>Mãos vazias |

<details>
<summary><strong>Ver o criador de personagens</strong></summary>

Use **Q / R** ou **LB / RB** para girar o personagem. **X** sorteia uma aparência.

![Prévia da Mineira com o capacete e a lanterna frontal](guia/telas/criacao.png)

</details>

<a id="talentos"></a>

## Talentos e atributos

| Barra | Ícone | Leitura |
|---|---|---|
| Vida | <img src="guia/icones/heart.png" width="34" alt="Vida"> | Começa com máximo de 100. Vigor e armadura ampliam a barra. |
| Mana | <img src="guia/icones/drop.png" width="34" alt="Mana"> | Reserva de 80 para defesa, magia e invocação. |
| Comida | <img src="guia/icones/food.png" width="34" alt="Comida"> | Cai com a distância percorrida a pé. Interfere no dano. |
| Experiência | <img src="guia/icones/star.png" width="34" alt="Experiência"> | Exibe o avanço da habilidade usada por último. |

Pratique para ganhar experiência. O nível é a parte inteira da raiz quadrada da experiência, até 100. A cada cinco níveis da habilidade, abra **C / L3** e invista um ponto nela. Cada ponto soma três níveis efetivos. Por exemplo, nível 5 com um talento equivale a 8 para os cálculos de bônus.

|  | Habilidade | Como praticar e o que muda |
|---|---|---|
| <img src="guia/icones/pick.png" width="32" alt="Picareta"> | Mineração | Quebre pedra ou minério. Cada nível soma 0,05 à força de mineração. |
| <img src="guia/icones/cow.png" width="32" alt="Montaria"> | Corrida | Percorra o mundo. Cada nível soma 0,48 pixel por segundo à velocidade base de 87. |
| <img src="guia/icones/sword.png" width="32" alt="Espada"> | Espada | Acerte golpes corpo a corpo, inclusive com a mão ou a picareta. |
| <img src="guia/icones/heart.png" width="32" alt="Vida"> | Vigor | Derrote inimigos ou faça entregas. Cada nível acrescenta 2 de vida. |
| <img src="guia/icones/bench.png" width="32" alt="Bancada"> | Ofício | Fabrique e negocie. Cada nível subtrai 0,12 do dano recebido antes do arredondamento. |
| <img src="guia/icones/bow.png" width="32" alt="Arco"> | Arco | Acerte flechas para aumentar o dano dos próximos disparos. |
| <img src="guia/icones/seed.png" width="32" alt="Semente"> | Cultivo | Colha frutos. Cada nível dá 1 ponto percentual de chance de colher uma fruta extra na horta. |
| <img src="guia/icones/rod.png" width="32" alt="Vara"> | Pesca | Fisgue peixes. Cada nível dá 2 pontos percentuais de chance de trazer um segundo peixe. |
| <img src="guia/icones/pot.png" width="32" alt="Caldeirão"> | Cozinha | Prepare salada e ensopado. Cada nível dá 0,8 ponto percentual de chance de obter uma porção extra. |
| <img src="guia/icones/staff.png" width="32" alt="Cajado"> | Magia | Acerte disparos de cajado ou cetro. |
| <img src="guia/icones/pet.png" width="32" alt="Familiar"> | Vínculo | Deixe o familiar ou a invocação acertar os alvos. |
| <img src="guia/icones/bomb.png" width="32" alt="Bomba"> | Explosivos | Acerte inimigos com bombas ou granadas. |

Cada nível efetivo da habilidade de combate usada soma 1,8% do dano base. Com 75 ou mais de comida, some 8%. Abaixo de 20, desconte 22%. Salada e ensopado acrescentam 25% por 90 segundos. Um acerto crítico multiplica o resultado por 1,6.

<details>
<summary><strong>Ver a distribuição dos doze talentos</strong></summary>

![Painel de habilidades](guia/telas/talentos.png)

</details>

[↑ Índice](#indice)

<a id="atlas"></a>

## Atlas das nove regiões

O mundo ocupa uma grade de **3.840 × 3.840 casas**, com a borda reservada. A semente orienta os setores internos e externos e desloca as arenas. O mapa abaixo usa a mesma função de regiões do jogo e mostra uma partida de exemplo. Os números marcam os guardiões. As cores indicam os biomas, sem desenhar cada árvore, túnel ou lago.

![Carta da semente 27473 com nove arenas e a posição das regiões](guia/atlas.png)

A Praia ocupa o centro até um raio de 145 casas. Poços e Muralhas dividem o território até a fronteira ondulada entre 451 e 519 casas. **Três selos** abrem os três grandes setores externos. O Jardim começa a 1.200 casas e a Caldeira a 1.390. O Abismo ocupa uma faixa ao norte a partir de 1.640 casas do centro.

Os selos abrem território. A picareta determina quais veios você consegue quebrar. A última coluna mostra o nível mínimo para minerar diretamente. As vinhetas reúnem o solo, as árvores, os arbustos e as rochas de cada região.

| Paisagem | Região e distância da arena | Selos para entrar | Minério | Peixe | Picareta |
|---|---|---|---|---|---|
| <img src="guia/regioes/0.png" width="127" alt="Praia do Farol"> | **1 · Praia do Farol**<br>≈ 65 casas | 0 | <img src="guia/icones/ore0.png" width="36" alt="Minério de cobre"><br>Cobre | <img src="guia/icones/fish0.png" width="44" alt="Tainha"><br>Tainha | 0 |
| <img src="guia/regioes/1.png" width="127" alt="Poços de Argila"> | **2 · Poços de Argila**<br>≈ 210 casas | 0 | <img src="guia/icones/ore1.png" width="36" alt="Minério de latão"><br>Latão | <img src="guia/icones/fish1.png" width="44" alt="Barbo"><br>Barbo | 1 |
| <img src="guia/regioes/2.png" width="127" alt="Muralhas de Sal"> | **3 · Muralhas de Sal**<br>≈ 325 casas | 0 | <img src="guia/icones/ore2.png" width="36" alt="Minério de ferro"><br>Ferro | <img src="guia/icones/fish2.png" width="44" alt="Sardinha"><br>Sardinha | 2 |
| <img src="guia/regioes/3.png" width="127" alt="Selva das Lanternas"> | **4 · Selva das Lanternas**<br>≈ 565 casas | 3 | <img src="guia/icones/ore3.png" width="36" alt="Minério de jade"><br>Jade | <img src="guia/icones/fish3.png" width="44" alt="Carpa"><br>Carpa | 3 |
| <img src="guia/regioes/4.png" width="127" alt="Lago de Vidro"> | **5 · Lago de Vidro**<br>≈ 605 casas | 3 | <img src="guia/icones/ore4.png" width="36" alt="Minério de turquesa"><br>Turquesa | <img src="guia/icones/fish4.png" width="44" alt="Kinguio"><br>Kinguio | 4 |
| <img src="guia/regioes/5.png" width="127" alt="Dunas do Sol"> | **6 · Dunas do Sol**<br>≈ 645 casas | 3 | <img src="guia/icones/ore5.png" width="36" alt="Minério de ouro"><br>Ouro | <img src="guia/icones/fish5.png" width="44" alt="Dourado"><br>Dourado | 5 |
| <img src="guia/regioes/6.png" width="127" alt="Jardim de Ametista"> | **7 · Jardim de Ametista**<br>≈ 1.250 casas | 6 | <img src="guia/icones/ore6.png" width="36" alt="Minério de opala"><br>Opala | <img src="guia/icones/fish6.png" width="44" alt="Truta"><br>Truta | 6 |
| <img src="guia/regioes/7.png" width="127" alt="Caldeira Rubra"> | **8 · Caldeira Rubra**<br>≈ 1.490 casas | 7 | <img src="guia/icones/ore7.png" width="36" alt="Minério de rubi"><br>Rubi | <img src="guia/icones/fish7.png" width="44" alt="Piranha"><br>Piranha | 7 |
| <img src="guia/regioes/8.png" width="127" alt="Abismo Violeta"> | **9 · Abismo Violeta**<br>≈ 1.750 casas | 8 | <img src="guia/icones/ore8.png" width="36" alt="Minério de ametista"><br>Ametista | <img src="guia/icones/fish8.png" width="44" alt="Enguia"><br>Enguia | 8 |

<details>
<summary><strong>Flora das nove regiões · Comparar árvores e arbustos</strong></summary>

A madeira e as sementes podem ser usadas em qualquer região. A silhueta e a cor das plantas ajudam a reconhecer o território.

| Região | Árvore | Arbusto |
|---|---|---|
| Praia do Farol | <img src="guia/icones/tree0.png" width="90" alt="Árvore de Praia do Farol"> | <img src="guia/icones/bush0.png" width="56" alt="Arbusto de Praia do Farol"> |
| Poços de Argila | <img src="guia/icones/tree1.png" width="90" alt="Árvore de Poços de Argila"> | <img src="guia/icones/bush1.png" width="56" alt="Arbusto de Poços de Argila"> |
| Muralhas de Sal | <img src="guia/icones/tree2.png" width="90" alt="Árvore de Muralhas de Sal"> | <img src="guia/icones/bush2.png" width="56" alt="Arbusto de Muralhas de Sal"> |
| Selva das Lanternas | <img src="guia/icones/tree3.png" width="90" alt="Árvore de Selva das Lanternas"> | <img src="guia/icones/bush3.png" width="56" alt="Arbusto de Selva das Lanternas"> |
| Lago de Vidro | <img src="guia/icones/tree4.png" width="90" alt="Árvore de Lago de Vidro"> | <img src="guia/icones/bush4.png" width="56" alt="Arbusto de Lago de Vidro"> |
| Dunas do Sol | <img src="guia/icones/tree5.png" width="90" alt="Árvore de Dunas do Sol"> | <img src="guia/icones/bush5.png" width="56" alt="Arbusto de Dunas do Sol"> |
| Jardim de Ametista | <img src="guia/icones/tree6.png" width="90" alt="Árvore de Jardim de Ametista"> | <img src="guia/icones/bush6.png" width="56" alt="Arbusto de Jardim de Ametista"> |
| Caldeira Rubra | <img src="guia/icones/tree7.png" width="90" alt="Árvore de Caldeira Rubra"> | <img src="guia/icones/bush7.png" width="56" alt="Arbusto de Caldeira Rubra"> |
| Abismo Violeta | <img src="guia/icones/tree8.png" width="90" alt="Árvore de Abismo Violeta"> | <img src="guia/icones/bush8.png" width="56" alt="Arbusto de Abismo Violeta"> |


</details>

<a id="luz"></a>

## Luz, portais e mapas

|  | Referência | Uso em campo |
|---|---|---|
| <img src="guia/icones/hand.png" width="45" alt="Mãos livres"> | Sem luz | Revela três casas. Rochas e muros interrompem a visão. |
| <img src="guia/icones/lamp.png" width="45" alt="Lanterna"> | Lanterna equipada | Revela seis casas e deixa as mãos livres. |
| <img src="guia/icones/torch.png" width="45" alt="Tocha"> | Tocha | Revela nove casas na mão ou até oito quando colocada no chão. Recupere com a mão ou a picareta. |
| <img src="guia/icones/light.png" width="45" alt="Luminária"> | Luminária | Ilumina até cinco casas. A fornalha e os portais também ajudam a explorar. |
| <img src="guia/icones/gate.png" width="45" alt="Portal"> | Portal | Chegue a menos de quatro casas do portal de uma região aberta ou vença seu guardião para conectá-lo. Interaja para viajar. |
| <img src="guia/icones/beacon.png" width="45" alt="Farol"> | Farol | Ponto central da rede e destino do retorno rápido. Interaja aqui com nove selos para encerrar a campanha. |

**M / View** abre o mapa. Alterne a escala com **Q / R** ou **LB / RB**, mova com as setas ou o direcional e marque sua posição com **E / A**. Uma área visitada continua registrada quando a luz se apaga. O Eco usa **L** para leste e **O** para oeste. A bússola ou a descoberta do guardião revela nome, direção e distância.

[↑ Índice](#indice)

<a id="bestiario"></a>

## Bestiário de campo

**51 inimigos · 9 guardiões · 19 ecos opcionais**. Os [seis colossos](#colossos) fazem parte dos 19 ecos. Na partida, use **H ou R3** para abrir o guia, **Q/R ou LB/RB** para trocar de região e **↑/↓** para escolher uma criatura. Há também uma [versão em texto](jogo/Bestiario.txt).

Abra uma região para ver quem vive ali. Observe a direção dos disparos, as marcas de queda e a posição dos escudos antes de se aproximar.

<details>
<summary><strong>01 · Praia do Farol</strong>　5 inimigos</summary>

| Criatura | Nome | Sinal de ataque e estratégia |
|---|---|---|
| <img src="guia/bestiario/0.gif" width="72" alt="Chapéu de Sal"> | **Chapéu de Sal** | Embala e investe em linha curta. |
| <img src="guia/bestiario/1.gif" width="72" alt="Baluarte de Ostra"> | **Baluarte de Ostra** | Carapaça frontal enquanto prepara o tranco. |
| <img src="guia/bestiario/2.gif" width="72" alt="Pingo de Mel"> | **Pingo de Mel** | Dorme até sofrer dano. Salta na posição marcada. |
| <img src="guia/bestiario/3.gif" width="72" alt="Sapo de Brasa"> | **Sapo de Brasa** | Saltarilho agressivo. Deixa uma brasa na queda. |
| <img src="guia/bestiario/17.gif" width="72" alt="Pérola Fugitiva"> | **Pérola Fugitiva** | Salta duas vezes e espirra gotas. |

</details>

<details>
<summary><strong>02 · Poços de Argila</strong>　9 inimigos</summary>

| Criatura | Nome | Sinal de ataque e estratégia |
|---|---|---|
| <img src="guia/bestiario/4.gif" width="72" alt="Arpoeiro de Barro"> | **Arpoeiro de Barro** | Recua e lança dois arpões espaçados. |
| <img src="guia/bestiario/5.gif" width="72" alt="Guarda da Várzea"> | **Guarda da Várzea** | Estoca em linha e se expõe por um instante. |
| <img src="guia/bestiario/6.gif" width="72" alt="Tatu de Turfa"> | **Tatu de Turfa** | Escava e emerge no círculo de lama. |
| <img src="guia/bestiario/7.gif" width="72" alt="Traça de Pavio"> | **Traça de Pavio** | Acelera em direção a quem carrega luz. |
| <img src="guia/bestiario/8.gif" width="72" alt="Quebra-casco"> | **Quebra-casco** | Investe e detona o solo ao arrancar. |
| <img src="guia/bestiario/9.gif" width="72" alt="Zangão de Cera"> | **Zangão de Cera** | Persegue com investidas alternadas. |
| <img src="guia/bestiario/10.gif" width="72" alt="Mandíbula Real"> | **Mandíbula Real** | Avança atrás de uma onda de impactos. |
| <img src="guia/bestiario/11.gif" width="72" alt="Barril de Bile"> | **Barril de Bile** | Explode após a corrida e deixa ácido. |
| <img src="guia/bestiario/12.gif" width="72" alt="Berço de Breu"> | **Berço de Breu** | Rompa a cápsula antes que as crias saiam. |

</details>

<details>
<summary><strong>03 · Muralhas de Sal</strong>　5 inimigos</summary>

| Criatura | Nome | Sinal de ataque e estratégia |
|---|---|---|
| <img src="guia/bestiario/13.gif" width="72" alt="Prospector de Sal"> | **Prospector de Sal** | Acelera e golpeia com a picareta. |
| <img src="guia/bestiario/14.gif" width="72" alt="Fagulha Velada"> | **Fagulha Velada** | Lança fogo que incendeia o chão. |
| <img src="guia/bestiario/15.gif" width="72" alt="Marreteiro"> | **Marreteiro** | Abre uma fissura com o martelo. |
| <img src="guia/bestiario/16.gif" width="72" alt="Faísca de Latão"> | **Faísca de Latão** | Salta uma descarga entre três marcas. |
| <img src="guia/bestiario/43.gif" width="72" alt="Broca de Bronze"> | **Broca de Bronze** | Ergue um escudo frontal e alterna tiros com avanço. |

</details>

<details>
<summary><strong>04 · Selva das Lanternas</strong>　7 inimigos</summary>

| Criatura | Nome | Sinal de ataque e estratégia |
|---|---|---|
| <img src="guia/bestiario/18.gif" width="72" alt="Olho de Samambaia"> | **Olho de Samambaia** | Oculta-se em um arbusto e dispara uma flecha longa. |
| <img src="guia/bestiario/19.gif" width="72" alt="Foice Verde"> | **Foice Verde** | Circula e corta pelos flancos. |
| <img src="guia/bestiario/20.gif" width="72" alt="Dente-de-cipó"> | **Dente-de-cipó** | Enraíza-se e prende os pés por um instante. |
| <img src="guia/bestiario/21.gif" width="72" alt="Jarra de Néctar"> | **Jarra de Néctar** | Salta e deixa veneno no ponto de queda. |
| <img src="guia/bestiario/22.gif" width="72" alt="Cigarra de Jade"> | **Cigarra de Jade** | Dispara duas asas de espinhos curvas. |
| <img src="guia/bestiario/23.gif" width="72" alt="Andarilho Oco"> | **Andarilho Oco** | Caminha devagar e dá um bote curto. |
| <img src="guia/bestiario/24.gif" width="72" alt="Caule de Mofo"> | **Caule de Mofo** | Dispara esporos que retardam. |

</details>

<details>
<summary><strong>05 · Lago de Vidro</strong>　5 inimigos</summary>

| Criatura | Nome | Sinal de ataque e estratégia |
|---|---|---|
| <img src="guia/bestiario/25.gif" width="72" alt="Siri de Cristal"> | **Siri de Cristal** | Cria bolhas que param no caminho. |
| <img src="guia/bestiario/26.gif" width="72" alt="Anêmona de Aço"> | **Anêmona de Aço** | Lança uma medusa seguida por um jato. |
| <img src="guia/bestiario/27.gif" width="72" alt="Gota de Orvalho"> | **Gota de Orvalho** | Salta e cria uma poça que desacelera. |
| <img src="guia/bestiario/28.gif" width="72" alt="Oráculo Azul"> | **Oráculo Azul** | Cura aliados feridos ou lança um disparo. |
| <img src="guia/bestiario/29.gif" width="72" alt="Sentinela de Vidro"> | **Sentinela de Vidro** | Acorda de perto e alinha um raio. |

</details>

<details>
<summary><strong>06 · Dunas do Sol</strong>　6 inimigos</summary>

| Criatura | Nome | Sinal de ataque e estratégia |
|---|---|---|
| <img src="guia/bestiario/30.gif" width="72" alt="Besouro de Pólvora"> | **Besouro de Pólvora** | Dá dois rasantes e explode ao morrer. |
| <img src="guia/bestiario/31.gif" width="72" alt="Véu de Areia"> | **Véu de Areia** | Combina três adagas e uma sequência de cortes. |
| <img src="guia/bestiario/32.gif" width="72" alt="Guardião do Cântaro"> | **Guardião do Cântaro** | Abre faixas de areia em cruz. |
| <img src="guia/bestiario/41.gif" width="72" alt="Ninfa da Duna"> | **Ninfa da Duna** | Salta de uma toca e dá uma estocada. |
| <img src="guia/bestiario/42.gif" width="72" alt="Escaravelho Solar"> | **Escaravelho Solar** | Traça uma curva de projéteis dourados. |
| <img src="guia/bestiario/44.gif" width="72" alt="Vigia de Óleo"> | **Vigia de Óleo** | Lança três bombas e ateia fogo à área. |

</details>

<details>
<summary><strong>07 · Jardim de Ametista</strong>　5 inimigos</summary>

| Criatura | Nome | Sinal de ataque e estratégia |
|---|---|---|
| <img src="guia/bestiario/35.gif" width="72" alt="Gema Faminta"> | **Gema Faminta** | Parece um veio até atacar de perto. |
| <img src="guia/bestiario/36.gif" width="72" alt="Astrolábio"> | **Astrolábio** | Varre o chão com dois feixes em ângulo. |
| <img src="guia/bestiario/37.gif" width="72" alt="Centelha Serrilhada"> | **Centelha Serrilhada** | Ataca em zigue-zague com uma cauda de impactos. |
| <img src="guia/bestiario/38.gif" width="72" alt="Caramujo de Quartzo"> | **Caramujo de Quartzo** | Fecha a concha e devolve uma salva de cristais. |
| <img src="guia/bestiario/45.gif" width="72" alt="Varredor de Opala"> | **Varredor de Opala** | Alterna uma rajada giratória e um laser. |

</details>

<details>
<summary><strong>08 · Caldeira Rubra</strong>　4 inimigos</summary>

| Criatura | Nome | Sinal de ataque e estratégia |
|---|---|---|
| <img src="guia/bestiario/33.gif" width="72" alt="Calango de Magma"> | **Calango de Magma** | Salta e espalha cinzas ardentes. |
| <img src="guia/bestiario/34.gif" width="72" alt="Borboleta de Fornalha"> | **Borboleta de Fornalha** | Lança fogo alternando as asas. |
| <img src="guia/bestiario/39.gif" width="72" alt="Verme de Enxofre"> | **Verme de Enxofre** | Emerge sob o alvo e exala fumaça cáustica. |
| <img src="guia/bestiario/40.gif" width="72" alt="Colônia Rubra"> | **Colônia Rubra** | Divide-se em duas crias ao morrer. |

</details>

<details>
<summary><strong>09 · Abismo Violeta</strong>　5 inimigos</summary>

| Criatura | Nome | Sinal de ataque e estratégia |
|---|---|---|
| <img src="guia/bestiario/46.gif" width="72" alt="Favo da Noite"> | **Favo da Noite** | Incuba larvas sob uma cortina de disparos. |
| <img src="guia/bestiario/47.gif" width="72" alt="Larva de Eclipse"> | **Larva de Eclipse** | Atravessa o alvo, deixando rastros lentos. |
| <img src="guia/bestiario/48.gif" width="72" alt="Saltador de Fenda"> | **Saltador de Fenda** | Troca de posição e ataca de lado. |
| <img src="guia/bestiario/49.gif" width="72" alt="Tecelã do Vazio"> | **Tecelã do Vazio** | Cria dois projéteis que corrigem a rota. |
| <img src="guia/bestiario/50.gif" width="72" alt="Carrasco Estelar"> | **Carrasco Estelar** | Fecha as laterais e golpeia o centro. |

</details>

[↑ Índice](#indice)　·　[Guardiões](#guardioes)　·　[Ecos](#ecos)

<a id="guardioes"></a>

## Os nove guardiões

Os selos seguem a ordem da tabela. A faixa com setas avisa que vem uma investida. Os círculos indicam onde haverá impacto. Abaixo da metade da vida, o intervalo entre ataques diminui.

Cada vitória conecta o portal da região e libera os ecos locais. Em dupla, os dois recuperam a vida e recebem 20 moedas, seis minérios locais e dois ensopados. O golpe final também dá a recompensa comum.

| Guardião | Arena | Vida solo no Normal | Como enfrentar |
|---|---|---:|---|
| <img src="guia/bestiario/51.gif" width="96" alt="Pinça de Coral"> | **Pinça de Coral**<br>Praia do Farol | 240 | Salta, bate as pinças e investe. Desvie para o lado. |
| <img src="guia/bestiario/52.gif" width="96" alt="Mariposa de Cera"> | **Mariposa de Cera**<br>Poços de Argila | 375 | Orbita a arena, solta espirais e deixa cera no rasante. |
| <img src="guia/bestiario/53.gif" width="96" alt="Sentinela de Sal"> | **Sentinela de Sal**<br>Muralhas de Sal | 510 | Teleporta e conjura fissuras. Abaixo de meia vida passa a golpear de perto. |
| <img src="guia/bestiario/54.gif" width="96" alt="Casco de Hera"> | **Casco de Hera**<br>Selva das Lanternas | 645 | Cruza a arena com raios e planta bulbos de cura. Destrua os bulbos. |
| <img src="guia/bestiario/55.gif" width="96" alt="Manta da Névoa"> | **Manta da Névoa**<br>Lago de Vidro | 780 | Mergulha entre vórtices, invoca anêmonas e inverte seus disparos. |
| <img src="guia/bestiario/56.gif" width="96" alt="Rei das Dunas"> | **Rei das Dunas**<br>Dunas do Sol | 915 | Alterna escavação, orbes guiados, besouros e cruzes de areia. |
| <img src="guia/bestiario/57.gif" width="96" alt="Tenaz de Opala"> | **Tenaz de Opala**<br>Jardim de Ametista | 1050 | Protege-se, abre uma espiral prismática e mira um feixe entre as garras. |
| <img src="guia/bestiario/58.gif" width="96" alt="Asa de Cinzas"> | **Asa de Cinzas**<br>Caldeira Rubra | 1185 | Persegue os dois jogadores com chuva de fogo e mergulha entre raios. |
| <img src="guia/bestiario/59.gif" width="96" alt="Devorador de Luz"> | **Devorador de Luz**<br>Abismo Violeta | 1320 | Três olhos protegem sua vida. Quebre-os e escape dos anéis e leques. |

[↑ Índice](#indice)　·　[Prévia da 1.5](guia/combate/Lume-1.5-Combate.mp4)

<a id="ecos"></a>

## Ecos opcionais

1. Derrote o guardião da região. Se já tiver o selo, vá direto ao pergaminho de pedidos perto do portal. Na Praia, procure ao norte do farol.
2. Interaja com **E ou A**. Alterne entre o pedido e os ecos usando **Q/R ou LB/RB**. Confira o retrato e a dica de combate antes de confirmar.
3. Confirme com **E ou A** para entrar na arena. Em dupla, cada pessoa pode escolher o mesmo eco para entrar na mesma luta. Também dá para chegar a pé.

A primeira vitória sobre cada eco concede **24 moedas e duas barras da região por jogador**. Repetições rendem cinco moedas e uma barra. O mundo registra as vitórias à parte dos nove selos. Você pode continuar enfrentando ecos após o final da campanha.

### Os treze ecos da 1.5

| Eco | Onde convocar | O que observar |
|---|---|---|
| <img src="guia/bestiario/60.gif" width="96" alt="Sino de Espuma"> | **Sino de Espuma**<br>Praia do Farol | Quica sobre o alvo e solta pérolas vivas ao pousar. |
| <img src="guia/bestiario/61.gif" width="96" alt="Caldeira de Cera"> | **Caldeira de Cera**<br>Poços de Argila | Cospe ácido e incuba duas cápsulas. Elimine-as antes da eclosão. |
| <img src="guia/bestiario/62.gif" width="96" alt="Locomotiva de Sal"> | **Locomotiva de Sal**<br>Muralhas de Sal | Mísseis incendiários, artilharia cruzada e uma arrancada blindada. |
| <img src="guia/bestiario/63.gif" width="96" alt="Rainha das Urzes"> | **Rainha das Urzes**<br>Selva das Lanternas | Alterna salto venenoso e chuva de espinhos. |
| <img src="guia/bestiario/64.gif" width="96" alt="Náutilo Lunar"> | **Náutilo Lunar**<br>Lago de Vidro | Fecha a rota com bolhas suspensas e salta por cima delas. |
| <img src="guia/bestiario/65.gif" width="96" alt="Orquídea de Osso"> | **Orquídea de Osso**<br>Dunas do Sol | Bate as garras, chama ninfas e fecha a arena deixando um corredor livre. |
| <img src="guia/bestiario/66.gif" width="96" alt="Coroa Boreal"> | **Coroa Boreal**<br>Jardim de Ametista | Miragens de gelo cruzam o feixe principal. Desvie do mergulho gelado. |
| <img src="guia/bestiario/67.gif" width="96" alt="Fole Vulcânico"> | **Fole Vulcânico**<br>Caldeira Rubra | Salta e lança brasas. Destrua as brasas vivas antes que o curem. |
| <img src="guia/bestiario/68.gif" width="96" alt="Leviatã do Ocaso"> | **Leviatã do Ocaso**<br>Abismo Violeta | Ecos de feixes se fecham sobre o alvo entre mergulhos e orbes. |
| <img src="guia/bestiario/69.gif" width="96" alt="Arraia da Tempestade"> | **Arraia da Tempestade**<br>Selva das Lanternas | Raios em grade com corredores, seguidos de um anel de descargas. |
| <img src="guia/bestiario/70.gif" width="96" alt="Espinha de Marfim"> | **Espinha de Marfim**<br>Lago de Vidro | Investidas longas, estilhaços radiais e crias quando ferida. |
| <img src="guia/bestiario/71.gif" width="96" alt="Muralha de Piche"> | **Muralha de Piche**<br>Caldeira Rubra | Destrua os dois lacres antes de atacar o centro. Evite a parede de impactos. |
| <img src="guia/bestiario/72.gif" width="96" alt="Viúva de Porcelana"> | **Viúva de Porcelana**<br>Abismo Violeta | Choca favos e cobre a arena com ácido e espectros. |

<a id="colossos"></a>

## Colossos da Maré · 1.6

[![Os seis colossos e suas regiões](guia/combate/colossos.png)](guia/combate/Lume-1.6-Colossos.mp4)

**[Ver os seis combates em vídeo](guia/combate/Lume-1.6-Colossos.mp4)**　·　[Como convocar](#ecos)

| Colosso | Região | Estratégia |
|---|---|---|
| <img src="guia/bestiario/73.gif" width="160" alt="Alísea do Trovão"> | **Alísea do Trovão**<br>Selva das Lanternas | As faixas elétricas alternam entre horizontal e vertical. Procure a passagem livre e destrua as flores que recuperam a vida da ave. |
| <img src="guia/bestiario/74.gif" width="160" alt="Serpente dos Recifes"> | **Serpente dos Recifes**<br>Lago de Vidro | O corpo tem nove segmentos. Acerte a pérola dourada para causar dano dobrado. Ela também dispara projéteis em círculo. Desvie da linha do mergulho. |
| <img src="guia/bestiario/75.gif" width="160" alt="Nivária da Geada"> | **Nivária da Geada**<br>Jardim de Ametista | O gelo reduz a velocidade antes do feixe. Atravesse as poças antes que o raio se acenda. Na volta do mergulho, procure uma brecha no anel de estacas. |
| <img src="guia/bestiario/76.gif" width="160" alt="Regente do Astrolábio"> | **Regente do Astrolábio**<br>Muralhas de Sal | Destrua os dois lacres que orbitam a armadura para expor o Regente. Quando os raios convergirem, saia do centro antes da explosão. |
| <img src="guia/bestiario/77.gif" width="160" alt="Umbra das Duas Luas"> | **Umbra das Duas Luas**<br>Abismo Violeta | O poço puxa os jogadores para o cruzamento dos feixes. Corra para fora da espiral e acompanhe os disparos das duas luas. |
| <img src="guia/bestiario/78.gif" width="160" alt="Draco da Fornalha"> | **Draco da Fornalha**<br>Caldeira Rubra | O sopro abre dois rastros de fogo em V. Saia pela lateral e guarde a esquiva para a investida. As brasas continuam perigosas após a passagem do dragão. |

[↑ Índice](#indice)　·　[Controles](#comandos)

<a id="missoes"></a>

## Correio, ruínas e tesouros

Procure o pergaminho ao norte do farol e perto dos portais. Leve os itens na mochila e interaja com o pedido para entregar. Cada viajante pode cumprir cada pedido uma vez por mundo. Além das moedas da tabela, você ganha **dois ensopados e 9 XP de Vigor**.

| Região | Pedido | Moedas | Trecho do pergaminho |
|---|---|---|---|
| Praia do Farol | <img src="guia/icones/log.png" width="30" alt="Madeira"> 6 × Madeira | 12 | “A luz apagou e os barcos perderam a costa.” |
| Poços de Argila | <img src="guia/icones/shroom.png" width="30" alt="Cogumelo"> 4 × Cogumelo | 15 | “Ouvi asas nos poços. Escondi o mapa no sal.” |
| Muralhas de Sal | <img src="guia/icones/seed.png" width="30" alt="Semente"> 8 × Semente | 18 | “As muralhas guardavam o caminho das raízes.” |
| Selva das Lanternas | <img src="guia/icones/food.png" width="30" alt="Fruta"> 6 × Fruta | 21 | “As árvores respiram quando o lago se enche.” |
| Lago de Vidro | <img src="guia/icones/fish4.png" width="30" alt="Kinguio"> 1 × Kinguio | 24 | “O vidro guarda o reflexo de um segundo sol.” |
| Dunas do Sol | <img src="guia/icones/rock.png" width="30" alt="Pedra"> 10 × Pedra | 27 | “Nas dunas, um olho vigia a última nascente.” |
| Jardim de Ametista | <img src="guia/icones/ingot.png" width="30" alt="Barra de opala"> 1 × Barra de opala | 30 | “A ametista cantou. A rocha começou a arder.” |
| Caldeira Rubra | <img src="guia/icones/bomb.png" width="30" alt="Bomba"> 3 × Bomba | 33 | “A cinza fez do farol um ponto negro no céu.” |
| Abismo Violeta | <img src="guia/icones/meat.png" width="30" alt="Ensopado"> 2 × Ensopado | 36 | “O mar só voltará quando a chama for inteira.” |

|  | Ponto de interesse | O que procurar |
|---|---|---|
| <img src="guia/icones/scroll.png" width="42" alt="Pergaminho"> | Pergaminho | Revela uma parte da história e o pedido local. |
| <img src="guia/icones/closed.png" width="42" alt="Tesouro"> | Tesouro | Oito moedas, três frutas e dois minérios locais. Fora das ruínas há ainda um item, como escudo, grimório, lanterna ou vara. |
| <img src="guia/icones/rune.png" width="42" alt="Fragmento"> | Ruína de quatro runas | Há uma perto de cada arena. O tesouro lacrado guarda um fragmento para a Espada auroral. |
| <img src="guia/icones/grave.png" width="42" alt="Lápide"> | Lápide | Recupere os objetos deixados ao cair no modo Normal ou Tempestade. Os atalhos e itens protegidos ficam com você. |

<details>
<summary><strong>Solução das ruínas e receita da Espada auroral</strong></summary>

Comece na runa do **norte** e avance para **leste → sul → oeste**. Um erro reinicia a sequência. Abra o tesouro central. Reúna um fragmento em cada uma de três ruínas e combine-os com uma barra de ouro na bigorna. A espada auroral acrescenta 22 ao dano base dos golpes da espada enquanto estiver na mochila.

</details>

<a id="arsenal"></a>

## Armas e ferramentas

Os valores de dano são anteriores a talentos, comida e críticos. **N** é o nível da peça, de 0 a 9. **S** é a quantidade de selos do mundo. Algumas peças usam o mesmo ícone na mochila, como o cetro e o cajado. O nome e o efeito distinguem os itens.

|  | Peça | Onde obter | Efeito |
|---|---|---|---|
| <img src="guia/icones/hand.png" width="42" alt="Mãos livres"> | Mãos livres | Atalho vazio | 6 de dano. Coleta árvores, cogumelos, arbustos, ovos, colheitas e tochas. |
| <img src="guia/icones/pick.png" width="42" alt="Picareta"> | Picareta | Mochila ou Mineira | 9 + 3 × N de dano. Minera pedra e veios ou desmonta construções. Durabilidade máxima de 120. |
| <img src="guia/icones/sword.png" width="42" alt="Espada"> | Espada | Mochila ou Corsário | 19 + 7 × N de dano em arco. |
| <img src="guia/icones/sword.png" width="42" alt="Espada auroral"> | Espada auroral | Ruínas e bigorna | Bônus passivo de 22 na espada. Continue atacando com a espada normal. |
| <img src="guia/icones/bow.png" width="42" alt="Arco"> | Arco | Bancada ou Arqueira | 15 + 6 × N por flecha. Dispara sem gastar mana ou munição. |
| <img src="guia/icones/staff.png" width="42" alt="Cajado"> | Cajado | Bancada ou Mística | 29 + 6 × N por projétil. Gasta 11 de mana. |
| <img src="guia/icones/staff.png" width="42" alt="Cetro"> | Cetro | Bigorna ou Domador | 18 + 5 × S por projétil. Gasta 11 de mana. |
| <img src="guia/icones/book.png" width="42" alt="Grimório"> | Grimório | Bigorna, tesouro ou Domador | Invoca um aliado por 45 segundos ao custo de 25 de mana. |
| <img src="guia/icones/bomb.png" width="42" alt="Bomba"> | Bomba | Bancada, tesouro ou Demolidor | 75 + 8 × S de dano em área. Destrói pedras, veios e árvores num quadrado de 5 × 5. |
| <img src="guia/icones/bomb.png" width="42" alt="Granada"> | Granada | Bancada, tesouro ou Demolidor | Mesmo dano da bomba, com lançamento mais rápido e distante. |
| <img src="guia/icones/rod.png" width="42" alt="Vara"> | Vara | Bancada, tesouro ou Pescador | Interaja com a água para lançar e de novo para fisgar. |
| <img src="guia/icones/hoe.png" width="42" alt="Enxada"> | Enxada | Bancada ou Agricultora | Transforma solo livre em terra preparada. |
| <img src="guia/icones/can.png" width="42" alt="Regador"> | Regador | Bancada ou Agricultora | Reabasteça na água para obter dez regas. |

<a id="equipar"></a>

## Equipamentos e aliados

Abra a mochila e passe ao painel de equipamentos. A linha verde identifica uma peça ativa. Selecione novamente para guardá-la. Desembarque antes de desativar o barco.

|  | Peça | Onde obter | Efeito |
|---|---|---|---|
| <img src="guia/icones/armor.png" width="42" alt="Armadura"> | Armadura | Bigorna | Cada nível dá +10 de vida máxima e reduz o dano recebido em 2,2 antes do arredondamento. |
| <img src="guia/icones/shield.png" width="42" alt="Escudo"> | Escudo | Bancada ou tesouro | Segure Shift ou LT. Cada bloqueio consome 8 de mana e deixa passar 25% do golpe antes das demais defesas. |
| <img src="guia/icones/lamp.png" width="42" alt="Lanterna"> | Lanterna | Bigorna, tesouro ou Batedor | Aumenta a visão mesmo com a arma na mão. |
| <img src="guia/icones/ring.png" width="42" alt="Anel solar"> | Anel solar | Bigorna | Eleva a chance de crítico de 8% para 22%. |
| <img src="guia/icones/finder.png" width="42" alt="Bússola"> | Bússola | Bigorna | Exibe distância e direção do próximo guardião. |
| <img src="guia/icones/pet.png" width="42" alt="Familiar"> | Familiar | Bancada | Um disparo por segundo contra alvos próximos, com dano base de 13 + 3 × S. A invocação usa o mesmo ataque. |
| <img src="guia/icones/cow.png" width="42" alt="Montaria"> | Montaria | Bancada | Soma 32 pixels por segundo e evita o gasto de comida durante o deslocamento. |
| <img src="guia/icones/boat.png" width="42" alt="Barco"> | Barco | Bancada | Entre na água andando. O barco aparece automaticamente e deixa uma esteira. |

[↑ Índice](#indice)

<a id="oficina"></a>

## Da coleta à oficina

As receitas consomem primeiro a mochila e depois os baús a menos de oito casas. Fique a até três casas de uma estação enquanto a usa. Um atalho aponta para um item da mochila, por isso trocar o atalho não apaga o objeto.

|  | Material | Fonte e rendimento |
|---|---|---|
| <img src="guia/icones/log.png" width="42" alt="Madeira"> | Madeira | Uma árvore rende 4 madeiras e 1 semente. |
| <img src="guia/icones/rock.png" width="42" alt="Pedra"> | Pedra | Pedra comum e veio mineral rendem 2 pedras por bloco. |
| <img src="guia/icones/ore0.png" width="42" alt="Minério de cobre"> | Minério de cobre | Cada veio rende também 2 minérios da região. O cobre aparece ao norte do farol. |
| <img src="guia/icones/ingot.png" width="42" alt="Barra de cobre"> | Barra de cobre | Funda 2 minérios do mesmo tipo. A fornalha produz 1 barra. |
| <img src="guia/icones/coin.png" width="42" alt="Moeda"> | Moeda | Inimigos, guardiões, pedidos, tesouros e venda de fruta. |
| <img src="guia/icones/nest.png" width="42" alt="Ovo"> | Ovo | Colete o ovo no terreno ou compre da mercadora. Usado no familiar e no grimório. |
| <img src="guia/icones/seed.png" width="42" alt="Semente"> | Semente | Corte árvores, colha frutos ou processe uma fruta na bancada. |
| <img src="guia/icones/rune.png" width="42" alt="Fragmento"> | Fragmento | Resolva as quatro runas e abra o tesouro da ruína. |

### Fabricação básica na mochila

|  | Resultado | Materiais | Uso |
|---|---|---|---|
| <img src="guia/icones/bench.png" width="36" alt="Bancada"> | Bancada | 4 × Madeira | Abre Construir e Energia. |
| <img src="guia/icones/torch.png" width="36" alt="Tocha"> | 4 × Tocha | 1 × Madeira | Luz portátil ou fixa. |
| <img src="guia/icones/bridge.png" width="36" alt="Ponte"> | 4 × Ponte | 1 × Madeira | Coloque sobre a água. |
| <img src="guia/icones/pick.png" width="36" alt="Picareta"> | Picareta | 2 × Madeira | Disponível até obter a primeira. |
| <img src="guia/icones/sword.png" width="36" alt="Espada"> | Espada | 2 × Madeira | Disponível até obter a primeira. |

### Bancada · Construir

|  | Resultado | Materiais | Uso |
|---|---|---|---|
| <img src="guia/icones/chest.png" width="36" alt="Baú"> | Baú | 3 × Madeira | Armazena pilhas e abastece receitas próximas. |
| <img src="guia/icones/oven.png" width="36" alt="Fornalha"> | Fornalha | 6 × Pedra | Funde minério em barras. |
| <img src="guia/icones/anvil.png" width="36" alt="Bigorna"> | Bigorna | 3 × Madeira + 4 × Pedra | Abre a Forja. |
| <img src="guia/icones/pot.png" width="36" alt="Caldeirão"> | Caldeirão | 2 × Madeira + 3 × Pedra | Prepara refeições e ração. |
| <img src="guia/icones/bed.png" width="36" alt="Cama"> | Cama | 4 × Madeira + 2 × Semente | Restaura a vida e fixa o ponto de retorno após a morte. |
| <img src="guia/icones/wall.png" width="36" alt="Muro"> | 4 × Muro | 2 × Pedra | Bloqueia caminho e visão. |
| <img src="guia/icones/floor.png" width="36" alt="Piso"> | 4 × Piso | 1 × Madeira | Reveste o terreno. |
| <img src="guia/icones/seed.png" width="36" alt="Semente"> | 3 × Semente | 1 × Fruta | Plante em terra preparada. |
| <img src="guia/icones/bench.png" width="36" alt="Conserto"> | Conserto | 1 × Pedra | Restaura a durabilidade para 120. |
| <img src="guia/icones/rod.png" width="36" alt="Vara"> | Vara | 4 × Madeira + 1 × Semente | Pesca em qualquer bioma. |
| <img src="guia/icones/boat.png" width="36" alt="Barco"> | Barco | 10 × Madeira + 2 × Pedra | Permite navegar. |
| <img src="guia/icones/bomb.png" width="36" alt="Bomba"> | 3 × Bomba | 3 × Pedra + 1 × Cogumelo | Explode pedra, árvores e inimigos. |
| <img src="guia/icones/hoe.png" width="36" alt="Enxada"> | Enxada | 3 × Madeira | Prepara terra. |
| <img src="guia/icones/can.png" width="36" alt="Regador"> | Regador | 2 × Madeira + 2 × Pedra | Contém dez cargas. |
| <img src="guia/icones/shield.png" width="36" alt="Escudo"> | Escudo | 5 × Madeira + 2 × Pedra | Reduz o dano ao defender. |
| <img src="guia/icones/bomb.png" width="36" alt="Granada"> | 2 × Granada | 1 × Barra de cobre + 2 × Bomba | Voa mais longe que a bomba. |
| <img src="guia/icones/pet.png" width="36" alt="Familiar"> | Familiar | 1 × Ovo + 3 × Cogumelo | Dispara contra inimigos. |
| <img src="guia/icones/cow.png" width="36" alt="Montaria"> | Montaria | 3 × Ração + 3 × Madeira | Acelera o deslocamento. |
| <img src="guia/icones/bow.png" width="36" alt="Arco"> | Arco | 3 × Madeira + 2 × Semente | Arma de alcance, se ainda não tiver uma. |
| <img src="guia/icones/staff.png" width="36" alt="Cajado"> | Cajado | 3 × Madeira + 2 × Cogumelo | Arma mágica, se ainda não tiver uma. |

<details>
<summary><strong>Ver a bancada</strong></summary>

![Receitas de construção](guia/telas/bancada.png)

</details>

<a id="forja"></a>

## Fundição e forja

Abra a **fornalha** e use dois minérios para fazer uma barra do mesmo material. Na **bigorna**, cada melhoria custa **duas barras do próximo nível e uma madeira**, por peça. Picareta, espada, arco e cajado precisam existir primeiro. A armadura começa na própria bigorna.

| Nível obtido | Fornalha | Barra | Veios da região |
|---|---|---|---|
| 1 | <img src="guia/icones/ore0.png" width="34" alt="Minério de cobre"> 2 × cobre | <img src="guia/icones/ingot.png" width="34" alt="Barra"> 1 × cobre | Praia do Farol |
| 2 | <img src="guia/icones/ore1.png" width="34" alt="Minério de latão"> 2 × latão | <img src="guia/icones/ingot.png" width="34" alt="Barra"> 1 × latão | Poços de Argila |
| 3 | <img src="guia/icones/ore2.png" width="34" alt="Minério de ferro"> 2 × ferro | <img src="guia/icones/ingot.png" width="34" alt="Barra"> 1 × ferro | Muralhas de Sal |
| 4 | <img src="guia/icones/ore3.png" width="34" alt="Minério de jade"> 2 × jade | <img src="guia/icones/ingot.png" width="34" alt="Barra"> 1 × jade | Selva das Lanternas |
| 5 | <img src="guia/icones/ore4.png" width="34" alt="Minério de turquesa"> 2 × turquesa | <img src="guia/icones/ingot.png" width="34" alt="Barra"> 1 × turquesa | Lago de Vidro |
| 6 | <img src="guia/icones/ore5.png" width="34" alt="Minério de ouro"> 2 × ouro | <img src="guia/icones/ingot.png" width="34" alt="Barra"> 1 × ouro | Dunas do Sol |
| 7 | <img src="guia/icones/ore6.png" width="34" alt="Minério de opala"> 2 × opala | <img src="guia/icones/ingot.png" width="34" alt="Barra"> 1 × opala | Jardim de Ametista |
| 8 | <img src="guia/icones/ore7.png" width="34" alt="Minério de rubi"> 2 × rubi | <img src="guia/icones/ingot.png" width="34" alt="Barra"> 1 × rubi | Caldeira Rubra |
| 9 | <img src="guia/icones/ore8.png" width="34" alt="Minério de ametista"> 2 × ametista | <img src="guia/icones/ingot.png" width="34" alt="Barra"> 1 × ametista | Abismo Violeta |

### Acessórios e peças especiais na bigorna

|  | Peça | Materiais |
|---|---|---|
| <img src="guia/icones/ring.png" width="36" alt="Anel solar"> | Anel solar | 2 × Barra de cobre + 18 × Moeda |
| <img src="guia/icones/sword.png" width="36" alt="Espada auroral"> | Espada auroral | 1 × Barra de ouro + 3 × Fragmento |
| <img src="guia/icones/lamp.png" width="36" alt="Lanterna"> | Lanterna | 1 × Barra de latão + 3 × Tocha |
| <img src="guia/icones/finder.png" width="36" alt="Bússola"> | Bússola | 2 × Barra de cobre + 5 × Moeda |
| <img src="guia/icones/staff.png" width="36" alt="Cetro"> | Cetro | 1 × Barra de cobre + 3 × Cogumelo |
| <img src="guia/icones/book.png" width="36" alt="Grimório"> | Grimório | 1 × Barra de cobre + 1 × Ovo |

<details>
<summary><strong>Ver fundição e forja</strong></summary>

![Fornalha com os minérios liberados](guia/telas/fundicao.png)

![Bigorna e melhoria de armadura](guia/telas/forja.png)

</details>

[↑ Índice](#indice)

<a id="comida"></a>

## Horta, pesca e cozinha

**Horta** · Prepare uma casa livre com a enxada, plante uma semente e use o regador cheio. A colheita fica pronta após 28 ciclos de um segundo com água. Uma planta rende três frutas, duas sementes e a chance de uma fruta extra por Cultivo. Um arbusto silvestre rende uma fruta e duas sementes.

**Pesca** · Com uma vara na mochila, mire na água e aperte **E / A**. A boia mergulha após 1,6 a 4,2 segundos. Quando surgir **FISGUE**, interaja de novo em até 2,4 segundos. Fique a até quatro casas da boia. A região onde a linha caiu define qual dos [nove peixes](#atlas) você recebe. Os cardumes visíveis são decorativos.

**Animal da praia** · Leve uma ração do caldeirão ao animal a leste do farol. Ele entrega três leites. A ração de viagem é um alimento diferente, reservado aos aventureiros.

|  | No campo | Interação |
|---|---|---|
| <img src="guia/icones/bush0.png" width="42" alt="Arbusto"> | Arbusto | Colha fruta e sementes. |
| <img src="guia/icones/soil.png" width="42" alt="Horta"> | Horta | O solo escurece quando regado. |
| <img src="guia/icones/crop.png" width="42" alt="Colheita"> | Colheita | Interaja para recolher a safra e as sementes. |
| <img src="guia/icones/cow.png" width="42" alt="Animal da praia"> | Animal da praia | Troque uma ração por três leites. |
| <img src="guia/icones/sea1.png" width="42" alt="Água"> | Água | Recarregue o regador ou lance a linha. |

### Caldeirão

|  | Resultado | Materiais | Uso |
|---|---|---|---|
| <img src="guia/icones/food.png" width="36" alt="Salada"> | Salada | 1 × Fruta + 1 × Cogumelo | Refeição com bônus de dano. |
| <img src="guia/icones/meat.png" width="36" alt="Ensopado"> | Ensopado | 2 × Fruta + 1 × Leite | Receita com leite. |
| <img src="guia/icones/seed.png" width="36" alt="Ração"> | Ração | 1 × Fruta + 1 × Semente | Sirva ao animal ou use na receita da montaria. |

**Ensopado de peixe** · Um peixe de qualquer região aberta e um cogumelo rendem **dois ensopados**. O bônus de Cozinha pode acrescentar outra porção.

Use **Q / direcional para cima** para comer na ordem abaixo. Vida e saciedade respeitam o máximo do personagem.

|  | Alimento | Vida | Comida | Origem ou benefício |
|---|---|---|---|---|
| <img src="guia/icones/meat.png" width="36" alt="Ensopado"> | Ensopado | +55 | +52 | +25% do dano base por 90 s. Também vem de pedidos e chefes. |
| <img src="guia/icones/food.png" width="36" alt="Salada"> | Salada | +55 | +52 | Mesmo bônus do ensopado. Comer de novo renova o tempo. |
| <img src="guia/icones/meat.png" width="36" alt="Ração de viagem"> | Ração de viagem | +21 | +22 | Kit inicial de algumas origens e tesouros. |
| <img src="guia/icones/food.png" width="36" alt="Fruta"> | Fruta | +21 | +22 | Arbusto, horta, inimigos, loja ou tesouro. |
| <img src="guia/icones/shroom.png" width="36" alt="Cogumelo"> | Cogumelo | +21 | +22 | Coleta no chão, kit da Chef ou loja. |
| <img src="guia/icones/pot.png" width="36" alt="Leite"> | Leite | +21 | +22 | Animal da praia ou mercadora. |

<details>
<summary><strong>Ver o caldeirão</strong></summary>

![Cozinha e quantidade de ingredientes](guia/telas/cozinha.png)

</details>

<a id="energia"></a>

## Energia e automação

Interaja com a **bancada** e passe para a segunda aba com **R / RB**. Monte uma linha de cabos a partir do gerador. A rede avança até **11 passos** na horizontal ou vertical. Um ponto verde indica que a peça recebe energia.

|  | Resultado | Materiais | Uso |
|---|---|---|---|
| <img src="guia/icones/generator.png" width="36" alt="Gerador"> | Gerador | 2 × Barra de cobre + 4 × Pedra | Alimenta as máquinas conectadas. |
| <img src="guia/icones/wire.png" width="36" alt="Cabo"> | 8 × Cabo | 1 × Barra de cobre | Ligue as peças pelas laterais. Diagonais não conduzem. |
| <img src="guia/icones/drill.png" width="36" alt="Broca"> | Broca | 1 × Barra de cobre + 3 × Pedra | A cada 12 segundos, deposita 1 minério da região no primeiro baú a até 4 casas. |
| <img src="guia/icones/spray.png" width="36" alt="Aspersor"> | Aspersor | 1 × Barra de cobre + 2 × Madeira | Rega plantações a menos de 3 casas. |
| <img src="guia/icones/light.png" width="36" alt="Luminária"> | 3 × Luminária | 1 × Barra de cobre | Luz fixa. Funciona sem cabo. |

**Uma oficina compacta** · Encoste a broca no gerador e um baú na broca. Use o outro lado do gerador para levar um cabo até o aspersor. Deixe a bancada perto do baú para fabricar sem retirar os materiais.

<details>
<summary><strong>Ver a aba Energia</strong></summary>

![Segunda aba da bancada](guia/telas/energia.png)

</details>

<a id="loja"></a>

## Mercadora do farol

<img src="guia/icones/merchant.png" width="56" alt="Mercadora"> A mercadora fica quatro casas para leste e uma para norte do farol. Interaja para comprar suprimentos ou vender a colheita.

|  | Você entrega | Você recebe |
|---|---|---|
| <img src="guia/icones/coin.png" width="36" alt="Vender 3 frutas"> | 3 × Fruta | 5 × Moeda |
| <img src="guia/icones/food.png" width="36" alt="Fruta"> | 2 × Moeda | 3 × Fruta |
| <img src="guia/icones/log.png" width="36" alt="Madeira"> | 3 × Moeda | 5 × Madeira |
| <img src="guia/icones/shroom.png" width="36" alt="Cogumelo"> | 3 × Moeda | 4 × Cogumelo |
| <img src="guia/icones/rock.png" width="36" alt="Pedra"> | 2 × Moeda | 6 × Pedra |
| <img src="guia/icones/nest.png" width="36" alt="Ovo"> | 12 × Moeda | 1 × Ovo |
| <img src="guia/icones/pot.png" width="36" alt="Leite"> | 3 × Moeda | 2 × Leite |
| <img src="guia/icones/ore0.png" width="36" alt="Minério de cobre"> | 5 × Moeda | 2 × Minério de cobre |
| <img src="guia/icones/ore1.png" width="36" alt="Minério de latão"> | 6 × Moeda | 2 × Minério de latão |
| <img src="guia/icones/ore2.png" width="36" alt="Minério de ferro"> | 7 × Moeda | 2 × Minério de ferro |
| <img src="guia/icones/ore3.png" width="36" alt="Minério de jade"> | 8 × Moeda | 2 × Minério de jade |
| <img src="guia/icones/ore4.png" width="36" alt="Minério de turquesa"> | 9 × Moeda | 2 × Minério de turquesa |
| <img src="guia/icones/ore5.png" width="36" alt="Minério de ouro"> | 10 × Moeda | 2 × Minério de ouro |
| <img src="guia/icones/ore6.png" width="36" alt="Minério de opala"> | 11 × Moeda | 2 × Minério de opala |
| <img src="guia/icones/ore7.png" width="36" alt="Minério de rubi"> | 12 × Moeda | 2 × Minério de rubi |
| <img src="guia/icones/ore8.png" width="36" alt="Minério de ametista"> | 13 × Moeda | 2 × Minério de ametista |

<details>
<summary><strong>Ver o balcão de trocas</strong></summary>

![Loja da mercadora](guia/telas/loja.png)

</details>

[↑ Índice](#indice)

<a id="comandos"></a>

## Controles rápidos

**Um analógico para andar e mirar.** Incline o esquerdo em uma das oito direções, inclusive nas diagonais. Ao soltar, o personagem continua virado para o mesmo lado. Os quatro cantos verdes marcam a casa vizinha onde você vai minerar, plantar, construir ou interagir. Para pescar, deixe a marca na água e aperte **A**.

Flechas, magias e explosivos seguem a direção indicada e conservam o alcance. Cada controle guarda sua própria direção. Na dupla mista, J1 continua com a mira livre do mouse.

| Ação | Teclado e mouse | Controle |
|---|---|---|
| Mover | WASD | Analógico esquerdo |
| Mirar | Mouse na tela de J1 | Uma casa na direção do analógico esquerdo |
| Atacar, minerar ou usar | Clique esquerdo | X ou RT |
| Interagir ou pescar | E ou clique direito | A |
| Trocar item | Roda ou 1 a 0 | LB e RB |
| Esquivar | Espaço | B |
| Defender com escudo | Shift | LT |
| Comer | Q | Direcional para cima |
| Voltar ao farol | R | Direcional para baixo |
| Selecionar tocha | F | LB ou RB até a tocha |
| Mochila | Tab ou I | Y |
| Talentos | C | L3 |
| Trocar painel ou aba | Q e R | LB e RB |
| Mapa | M | View ou Select |
| Ajuda e bestiário | H | R3 |
| Alternar região ou eco no respectivo painel | Q e R | LB e RB |
| Confirmar em menus | Enter ou E | A |
| Fechar menu pessoal | Esc | B |
| Pausa e opções | Esc | Start |
| Tela cheia | F11 | — |

A esquiva concede 0,31 segundo de invulnerabilidade e recarrega em 1,23 segundo. A mana máxima é 80 e se recupera em 9 pontos por segundo, ou 2 enquanto você defende. Em **Pausa** você pode ajustar zoom, som e brilho.

<a id="projeto"></a>

## Partidas e projeto

**Salvamento** · O jogo salva a cada 30 segundos de simulação e ao sair normalmente. Para fazer backup, feche o jogo e copie a pasta inteira `%APPDATA%\Godot\app_userdata\Lume das Marés`. A versão 1.6 abre partidas da 1.2 até a 1.5. Extraia cada atualização em uma pasta própria.

- **Personagem** leva aparência, mochila, equipamentos, habilidades e talentos para outros mundos, inclusive itens do Criativo. Para começar do zero, crie outro viajante.
- **Mundo** guarda semente, descobertas, construções, baús, selos da campanha e vitórias nos ecos. Cada visitante tem posição, cama, marca e pedidos próprios nesse mundo.
- **Recuperação** mantém um catálogo anterior e alterna três arquivos de dados por mundo. O [manual](jogo/LEIA-ME.txt) explica a importação de partidas antigas.

| Pasta | Conteúdo |
|---|---|
| [jogo](jogo/) | Edição offline de Windows x64 com motor, dados, atalho e manual. |
| [projeto](projeto/) | Projeto Godot 4.8 editável, com código, cenas, arte, áudio e testes. |
| [guia](guia/) | Retratos, ícones, mapa, encontros e imagens de interface deste guia. |

### Abrir no Godot 4.8

[Baixe o projeto editável](https://github.com/marmitero/projeto-lume/archive/refs/heads/godot-1.6.zip), extraia o ZIP e importe **project.godot** no editor. Se você clonou a branch principal, abra [projeto/project.godot](projeto/project.godot). Use **F5** para jogar. Para exportar, instale os modelos de exportação do Godot 4.8 e escolha uma pasta de saída para o perfil Windows. Mantenha `Lume.exe` e `Lume.pck` juntos.

A edição 1.6 passou por 323 verificações automatizadas no projeto e outras 323 no pacote exportado. Os testes usam entradas simuladas e encontros acelerados. A migração de uma partida da 1.5 também foi conferida com dois perfis.

Na pasta que contém `project.godot`, com o comando `godot` disponível no PATH, rode os testes de integração.

```sh
godot --headless --import
godot --headless -- --test
```

O [guia técnico](projeto/README.md) detalha a arquitetura, os testes e o sistema de água. Para consultar o balanceamento da versão 1.6, veja [World.gd](projeto/World.gd). A organização dos perfis está em [Expeditions.gd](projeto/Expeditions.gd).

### Sobre as imagens e os créditos

As figuras usam os sprites e as camadas do jogo. Os retratos animados percorrem as poses dos atlas [da fauna](projeto/arte/fauna.png) e [dos colossos](projeto/arte/gigantes.png). Os vídeos mostram simulações de combate com personagens de teste. As paisagens são composições ilustrativas. As telas e lutas foram montadas a partir dos comandos de desenho de partidas de teste. O mapa mostra a divisão de regiões de uma semente específica. As cores e os rótulos da carta foram acrescentados para orientar a leitura.

Arte e conteúdo de **Lume das Marés** · Música original gerada com Sound · Efeitos sintetizados · Tipografia [DejaVu](projeto/Fonte.txt) · [Godot Engine](projeto/Godot.txt) e [bibliotecas](projeto/Godot-Bibliotecas.txt).

[Voltar ao guia](#indice)　·　[Baixar o jogo](https://github.com/marmitero/projeto-lume/archive/refs/heads/windows-1.6.zip)
