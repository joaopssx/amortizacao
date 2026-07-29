# Calculadora de amortização em COBOL

Esse é um projeto que eu fiz pra aprender COBOL. A ideia foi pegar um problema
de verdade da area de banco (calcular as parcelas de um emprestimo) ao inves de
ficar so no "hello world".

O programa monta a tabela de amortização de um emprestimo, mês a mês, mostrando
quanto é juros, quanto é amortização, o valor da parcela e o saldo que ainda
falta pagar. Ele faz nos dois sistemas mais usados: **Price** (parcela fixa) e
**SAC** (amortização fixa).

Escolhi COBOL porque é a linguagem que ainda roda em muito sistema de banco por
ai, então achei que valia a pena começar por um exemplo que tem a ver com isso.


## O que ele faz

- calcula a tabela completa mês a mês
- funciona pros dois sistemas: Price e SAC
- mostra o resultado na tela E salva num arquivo chamado `relatorio.txt`
- no final soma o total de juros pagos e o total amortizado


## Como rodar

Primeiro precisa ter o GnuCOBOL instalado. Eu instalei pelo MSYS2:

```
pacman -S mingw-w64-ucrt-x86_64-gnucobol
```

Depois, no windows, é so rodar o script que eu deixei pronto (ele ja acerta o
PATH e as variaveis que o cobc precisa):

```
.\build.ps1 amortizacao.cob
```

Se voce abrir a pasta no VSCode da pra apertar **Ctrl+Shift+B** que ele compila
e roda direto, sem precisar digitar nada (isso ta configurado no arquivo
`.vscode/tasks.json`).

Se preferir compilar na mão dentro do terminal do MSYS2 (UCRT64):

```
cobc -x -o amortizacao.exe amortizacao.cob
./amortizacao.exe
```


## Mudando os valores

Por enquanto os dados do emprestimo estão fixos dentro do proprio codigo, la no
começo da WORKING-STORAGE:

```
01 WS-PRINCIPAL   PIC 9(9)V99 VALUE 50000.00.
01 WS-TAXA        PIC 9V9(6)  VALUE 0.010000.
01 WS-PARCELAS    PIC 9(3)    VALUE 12.
01 WS-SISTEMA     PIC X       VALUE "P".
```

- WS-PRINCIPAL = valor do emprestimo
- WS-TAXA = juros por mês (0.010000 é 1% ao mês)
- WS-PARCELAS = em quantas vezes
- WS-SISTEMA = "P" pra Price ou "S" pra SAC

É so trocar os valores e compilar de novo.


## A conta por tras

**SAC** é o mais simples. A amortização é sempre igual (valor do emprestimo
dividido pelo numero de parcelas). Os juros é o saldo devedor vezes a taxa, e
como o saldo vai caindo todo mês, os juros caem junto. Por isso a parcela vai
ficando mais barata com o tempo.

**Price** a parcela é sempre a mesma do começo ao fim. Pra achar esse valor fixo
usei aquela formula:

```
parcela = principal * ( i * (1+i)^n ) / ( (1+i)^n - 1 )
```

onde `i` é a taxa e `n` é o numero de parcelas. A parte do `(1+i)^n` eu fiz num
laço, multiplicando `(1+i)` por ele mesmo `n` vezes, que foi o jeito que eu
consegui entender melhor do que tentar usar função pronta.


## Coisas que ainda quero melhorar

- ler os dados de um arquivo de entrada em vez de deixar chumbado no codigo
- arrumar o arredondamento da ultima parcela (as vezes sobra 1 ou 4 centavos no
  saldo final, por causa das casas decimais)
- deixar escolher se a taxa é mensal ou anual e converter automatico
- tratar uns casos estranhos, tipo taxa zero ou emprestimo em 1 parcela so
- talvez gerar os dois relatorios (Price e SAC) lado a lado pra comparar


## Estrutura dos arquivos

- `amortizacao.cob` - o programa
- `build.ps1` - script que compila e roda no windows
- `relatorio.txt` - sai depois que roda, é a tabela salva em arquivo
- `.vscode/tasks.json` - pra rodar com Ctrl+Shift+B no VSCode
- `hello.cob` - meu primeiro teste, so pra ver se o cobol tava funcionando
