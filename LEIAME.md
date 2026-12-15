# RoDevKit em português

Revise scripts de Roblox localmente com Python 3.10 ou superior. Abra o terminal na pasta extraída e execute cada comando separadamente.

~~~powershell
python rodevkit.py scan examples
python rodevkit.py diff examples/antes.rbxmx examples/depois.rbxmx
python rodevkit.py docs examples/Review.luau > referencia.md
~~~

O primeiro comando encontra uma variável possivelmente sem uso e dois pontos para revisar o desempenho. O segundo mostra a mudança de velocidade de 8 para 16. O terceiro cria um índice de funções com os comentários iniciados por três hífens.

Para revisar seu projeto, substitua examples pelo caminho da pasta entre aspas. A análise aceita .lua, .luau, .rbxlx e .rbxmx. A comparação exige dois arquivos XML do Roblox. Acrescente `--summary` ao diff para ocultar o código. Use arquivos confiáveis e confira o conteúdo antes de publicar relatórios.

O código de saída 1 indica avisos ou diferenças. O código 2 indica erro de entrada. Os avisos são sugestões de revisão. O programa não mede o tempo de execução e pode confundir escopos. Confira cada ocorrência antes de apagar código.

## Plugin experimental

Em um projeto vazio, copie o conteúdo de [RoDevKit.luau](plugin/RoDevKit.luau) para um Script, selecione-o e use **Plugins → Save as Local Plugin**. Remova o Script temporário depois de salvar. Cole o exemplo Review.luau em um ModuleScript, selecione-o e clique em **Scan selection**. Confira a janela Output. São esperados os avisos P01 e P02. Troque wait por task.wait e repita. Deve sobrar apenas P02.

O plugin ainda precisa de validação no Studio. Ele procura apenas os dois padrões de desempenho e pode sinalizar textos e comentários. As outras funções estão disponíveis pelo terminal.
