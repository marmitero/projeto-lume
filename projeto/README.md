# Lume das Marés 1.6

Importe project.godot no Godot 4.8 estável. O arquivo jogar.bat desta pasta procura o editor em GODOT_EXE, na pasta do projeto ou no PATH. O ZIP de Windows inclui o motor. O Guia.txt explica o início da campanha, os controles e a mudança de salvamento.

## Colossos da maré

O controle usa a última direção do analógico esquerdo em oito sentidos. A marca verde aponta a casa vizinha para construir, colher, pescar e atacar. Flechas e magias seguem nessa direção. No modo misto o mouse continua livre para J1.

Os seis colossos ocupam os índices 73 a 78. As doze poses por criatura estão em arte/gigantes.png, com peças articuladas da serpente na última faixa. O gerador opcional tools/gigantes.cpp emite pixels RGBA de 1920 × 896. A arte pronta acompanha o projeto.

## Bestiário e ecos

As 79 fichas estão em [Bestiario.txt](Bestiario.txt) e no guia dentro da partida. Abra com H ou R3, avance com Q/R ou LB/RB e escolha uma criatura pelas setas. O pergaminho de pedidos oferece desafios extras depois que o guardião regional cai.

- Fauna.gd contém os nomes, comportamentos e grupos regionais. Os índices de 0 a 50 representam a fauna local, de 51 a 59 os guardiões e de 60 a 78 os ecos opcionais.
- World.gd controla os ataques, saltos, mergulhos, zonas persistentes, feixes, projéteis e invocações. O campo sid preserva a espécie. Criaturas de partidas antigas usam a família e a região como referência. O registro de ruínas reserva chaves negativas para os ecos vencidos.
- View.gd desenha avisos de ataque, luz, silhuetas, ícones e páginas do guia. O atlas arte/fauna.png contém quatro poses por criatura. O gerador de pixel art em tools/fauna.cpp é opcional.
- Os testes simulam cada espécie, as duas fases da campanha, a convocação compartilhada e a separação entre selos e ecos. Faça backup antes de voltar a uma versão antiga.

Para o estudo dos estilos de ataque foram consultados os índices [Bosses](https://corekeeper.atma.gg/en/Bosses) e [Enemies](https://corekeeper.atma.gg/en/Enemies) e as fichas vinculadas da Core Keeper Wiki. As criaturas do Lume têm nomes e arte próprios. Os ataques interpretam ideias de combate e têm regras e valores específicos do jogo.

## Código

- Main.gd distribui dispositivos, controla a seleção de mundo e personagem e contém os testes de integração.
- Expeditions.gd salva perfis e visitas separadamente. O catálogo aponta para a geração de cada mapa. A primeira abertura importa cópias compatíveis da 1.1 sem escrever nos arquivos antigos.
- Avatar.gd compõe as camadas de aparência para a prévia e o personagem em movimento.
- World.gd mantém o terreno, as partidas, as origens, os golpes e as receitas. O mundo finito usa uma grade de 3.840 × 3.840 casas, com a borda reservada. Cada bloco de 32 × 32 é gerado sob demanda. O cache comporta 96 blocos. O save registra a semente e as alterações do terreno. Uma célula explicitamente vazia indica que o recurso foi removido.
- View.gd desenha as câmeras recortadas, a interface, as camadas de pernas e tronco, braços, ferramentas, efeitos de partículas e iluminação multiplicativa. Os sprites ficam em arte/mare.png e os recortes em Atlas.gd.
- As técnicas de efeitos foram estudadas na [documentação do PixelFX](https://github.com/BigTwoFly/PixelFx/blob/main/docs/AUTHORING.md). Os efeitos usam rotinas próprias em GDScript. O jogo não requer o PixelFX.
- Main.tscn inicia o projeto em OpenGL Compatibility. Não há dependências de servidor.

## Personagens

A arte dos viajantes fica em Avatar.gd. Cada camada combina padrões de pixels e cores da aparência salva. O desenho usa uma grade de 29 × 37 pixels, com o centro em x = 14, o pivô em y = 31 e as solas em y = 34. As camadas de pernas, braço posterior, tronco, mangas e cabeça são compostas nessa ordem no editor. As direções internas 0, 1, 2 e 3 correspondem a frente, esquerda, direita e costas. O editor percorre 0, 2, 3 e 1 ao girar.

O método shoulder fornece o encaixe das mangas de acordo com a direção e o tipo de corpo. Durante as ações, View.gd calcula o cotovelo e o pulso entre o tronco e a empunhadura. O mesmo ponto posiciona a mão e o item. O ciclo de passos tem oito quadros. Ocean.gd usa uma composição plana da aparência para desenhar o reflexo. O visual novo não altera alcance, colisão, bônus de classe nem dados do perfil.

Os testes de aparência conferem o encaixe dos ombros nos dois corpos, os seis estilos, o giro, o piscar, os limites das camadas e as sete opções de personalização.

## Marés e recifes

Ocean.gd compõe o fundo, o recorte de margem em oito direções, reflexos em faixas, recifes, peixes, espuma e ondulações. A câmera mantém em cache os contornos do terreno. Uma ponte conta como água para o cálculo das margens vizinhas e cobre os efeitos onde há tábuas. A iluminação e a névoa vêm da mesma câmera do jogador. Os efeitos transitórios compartilhados têm limite de 32 eventos e não integram o arquivo de salvamento.

O atlas em arte/recife.png já está pronto para o jogo. O gerador opcional está em tools/oceano.cpp com instruções no cabeçalho. A pasta tools é ignorada pelo importador. As duas camadas animadas têm 32 quadros cada e usam coordenadas do mundo. Os peixes decorativos não afetam a probabilidade de pesca.

Para testar somente água e pontes, use `godot --headless -- --test --coast` após importar. A opção adicional `--frames` registra as operações de desenho das duas câmeras, incluindo recortes do atlas marinho identificados pela letra o.

## Verificação

No diretório deste projeto, com o editor no PATH, use os comandos abaixo.

```
godot --headless --import
godot --headless -- --test
godot --headless --export-pack Windows ../Lume.pck
```

Os testes usam eventos simulados e nomes temporários com prefixo CheckLume12_. Cobrem migração, persistência de personagens em dois mundos, alternância solo e dupla, botões, estações e menus. Inclui kits iniciais, combate, mapas, luzes, geração por semente, coop local, fabricação, automação, descoberta, gravação e recuperação. Os encontros acelerados reposicionam a dupla, atribuem armas e usam invulnerabilidade para verificar as transições. Não medem dificuldade em tempo real. A opção adicional --frames registra comandos de desenho em JSON.

Para recompilar o executável, instale os modelos de exportação do Godot 4.8. Escolha Windows Desktop x86_64 e mantenha o pacote PCK junto ao executável de mesmo nome. A 1.6 abre diretamente os mundos e personagens das versões 1.2 a 1.5. O nome do aplicativo e o formato dos arquivos de salvamento foram mantidos.
