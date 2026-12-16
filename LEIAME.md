![RoDevKit — Revisão local de código para Roblox](banner.svg)

[![Instalar no Roblox Studio](install.svg)](https://create.roblox.com/store/asset/134047462712097/RoDevKit-Luau-Script-Analyzer) · [Guia de instalação](#painel-do-studio-experimental) · [![Tests](https://github.com/beatrisgleiwo-a11y/RoDevKit/actions/workflows/tests.yml/badge.svg)](https://github.com/beatrisgleiwo-a11y/RoDevKit/actions/workflows/tests.yml)

[English](README.md) · [Plugin](plugin/RoDevKit.luau) · [Exemplos](examples) · [Licença MIT](LICENSE)

# RoDevKit em português

**Revise seus scripts sem enviar o jogo para um servidor.** No Studio, escolha um aviso para abrir a linha correspondente. No terminal, compare duas versões do jogo ou gere um índice das funções.

## Primeiros passos

[Baixe o projeto em ZIP](https://github.com/beatrisgleiwo-a11y/RoDevKit/archive/refs/heads/main.zip) e extraia os arquivos.

Revise scripts de Roblox localmente com Python 3.10 ou superior. Abra o terminal na pasta extraída e execute cada comando separadamente.

~~~powershell
python rodevkit.py scan examples
python rodevkit.py diff examples/antes.rbxmx examples/depois.rbxmx
python rodevkit.py docs examples/Review.luau > referencia.md
~~~

O primeiro comando encontra uma variável possivelmente sem uso e dois pontos para revisar o desempenho. O segundo mostra a mudança de velocidade de 8 para 16. O terceiro cria um índice de funções com os comentários iniciados por três hífens.

Para revisar seu projeto, substitua examples pelo caminho da pasta entre aspas. A análise aceita .lua, .luau, .rbxlx e .rbxmx. A comparação exige dois arquivos XML do Roblox. Acrescente `--summary` ao diff para ocultar o código. Use arquivos confiáveis e confira o conteúdo antes de publicar relatórios.

O código de saída 1 indica avisos ou diferenças. O código 2 indica erro de entrada. Os avisos são sugestões de revisão. O programa não mede o tempo de execução e pode confundir escopos. Confira cada ocorrência antes de apagar código.

## Painel do Studio (experimental)

[Instale o RoDevKit gratuitamente pela Loja do Criador](https://create.roblox.com/store/asset/134047462712097/RoDevKit-Luau-Script-Analyzer). Abra **Plugins → RoDevKit** e escolha **Demo** para ver três exemplos.

**Instalação manual.** Copie plugin/RoDevKit.luau como RoDevKit.lua para a pasta de plugins locais do Studio. Reinicie o Studio e abra Plugins → RoDevKit. Evite manter duas versões instaladas.

- **Projeto** revisa os scripts acessíveis no projeto aberto.
- **Seleção** revisa os scripts selecionados e seus descendentes.
- **Demo** mostra três resultados fictícios sem alterar o jogo.
- **Todos**, **Avisos** e **Dicas** filtram os resultados. Clique em um resultado real para abrir a linha no editor. Execute novamente após editar o código.

R01 indica uma possível atribuição em uma condição. P01 sugere revisar wait(). P02 sinaliza a busca de descendentes. As regras são aproximadas e não medem desempenho. D01, comparação e documentação continuam disponíveis no terminal.

## Novas verificações no painel e no terminal

- **R02** indica uma comparação como `not a == b`. Para negar o resultado inteiro, escreva `not (a == b)`.
- **R03** detecta `while true do end` sozinho em uma linha. Remova o loop vazio para evitar travamentos.
- **P03** sinaliza chamadas de `spawn` ou `delay`. Confira os tempos de execução antes de migrar para a biblioteca task.

Os avisos não alteram o código. A demonstração mantém os três exemplos originais.
