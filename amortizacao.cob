       IDENTIFICATION DIVISION.
       PROGRAM-ID. AMORT.
       AUTHOR. JOAO.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ARQ-SAIDA ASSIGN TO "relatorio.txt"
               ORGANIZATION IS LINE SEQUENTIAL.

       DATA DIVISION.
       FILE SECTION.
       FD ARQ-SAIDA.
       01 REG-SAIDA           PIC X(80).

       WORKING-STORAGE SECTION.
       01 WS-PRINCIPAL        PIC 9(9)V99 VALUE 50000.00.
       01 WS-TAXA             PIC 9V9(6)  VALUE 0.010000.
       01 WS-PARCELAS         PIC 9(3)    VALUE 12.
       01 WS-SISTEMA          PIC X       VALUE "P".

       01 WS-SALDO            PIC 9(9)V99.
       01 WS-AMORT            PIC 9(9)V99.
       01 WS-JUROS            PIC 9(9)V99.
       01 WS-PARCELA          PIC 9(9)V99.
       01 WS-UM-MAIS-I        PIC 9V9(6).
       01 WS-POTENCIA         PIC 9(4)V9(9).
       01 WS-CONTA            PIC 9(3).
       01 WS-TOTAL-JUROS      PIC 9(9)V99 VALUE 0.
       01 WS-TOTAL-AMORT      PIC 9(9)V99 VALUE 0.

       01 WS-LINHA            PIC X(80).

       01 LINHA-P.
          05 LP-LABEL         PIC X(22).
          05 LP-VALOR         PIC Z(8)9.99.

       01 LINHA-T.
          05 LT-LABEL         PIC X(22).
          05 LT-VALOR         PIC 9.9(6).

       01 LINHA-N.
          05 LN-LABEL         PIC X(22).
          05 LN-VALOR         PIC ZZ9.

       01 LINHA-CAB.
          05 FILLER           PIC X(4)  VALUE "PARC".
          05 FILLER           PIC X(4)  VALUE SPACES.
          05 FILLER           PIC X(11) VALUE "AMORTIZACAO".
          05 FILLER           PIC X(9)  VALUE SPACES.
          05 FILLER           PIC X(5)  VALUE "JUROS".
          05 FILLER           PIC X(7)  VALUE SPACES.
          05 FILLER           PIC X(7)  VALUE "PARCELA".
          05 FILLER           PIC X(9)  VALUE SPACES.
          05 FILLER           PIC X(5)  VALUE "SALDO".

       01 LINHA-DET.
          05 FILLER           PIC X(1)  VALUE SPACES.
          05 DET-PARC         PIC 9(3).
          05 FILLER           PIC X(3)  VALUE SPACES.
          05 DET-AMORT        PIC Z(8)9.99.
          05 FILLER           PIC X(2)  VALUE SPACES.
          05 DET-JUROS        PIC Z(8)9.99.
          05 FILLER           PIC X(2)  VALUE SPACES.
          05 DET-PARCELA      PIC Z(8)9.99.
          05 FILLER           PIC X(2)  VALUE SPACES.
          05 DET-SALDO        PIC Z(8)9.99.

       PROCEDURE DIVISION.
       PRINCIPAL-PROCESSO.
           OPEN OUTPUT ARQ-SAIDA
           PERFORM CABECALHO
           EVALUATE WS-SISTEMA
              WHEN "S"
                 PERFORM CALCULA-SAC
              WHEN "P"
                 PERFORM CALCULA-PRICE
              WHEN OTHER
                 PERFORM ERRO-SISTEMA
           END-EVALUATE
           PERFORM RODAPE
           CLOSE ARQ-SAIDA
           STOP RUN.

       CABECALHO.
           MOVE SPACES TO WS-LINHA
           MOVE "RELATORIO DE AMORTIZACAO" TO WS-LINHA
           PERFORM GRAVA-LINHA
           MOVE SPACES TO WS-LINHA
           PERFORM GRAVA-LINHA
           MOVE "PRINCIPAL:" TO LP-LABEL
           MOVE WS-PRINCIPAL TO LP-VALOR
           MOVE LINHA-P TO WS-LINHA
           PERFORM GRAVA-LINHA
           MOVE "TAXA MENSAL:" TO LT-LABEL
           MOVE WS-TAXA TO LT-VALOR
           MOVE LINHA-T TO WS-LINHA
           PERFORM GRAVA-LINHA
           MOVE "NUMERO DE PARCELAS:" TO LN-LABEL
           MOVE WS-PARCELAS TO LN-VALOR
           MOVE LINHA-N TO WS-LINHA
           PERFORM GRAVA-LINHA
           MOVE SPACES TO WS-LINHA
           PERFORM GRAVA-LINHA.

       CALCULA-SAC.
           MOVE SPACES TO WS-LINHA
           MOVE "SISTEMA: SAC" TO WS-LINHA
           PERFORM GRAVA-LINHA
           MOVE LINHA-CAB TO WS-LINHA
           PERFORM GRAVA-LINHA
           COMPUTE WS-AMORT ROUNDED = WS-PRINCIPAL / WS-PARCELAS
           MOVE WS-PRINCIPAL TO WS-SALDO
           PERFORM VARYING WS-CONTA FROM 1 BY 1
                   UNTIL WS-CONTA > WS-PARCELAS
              COMPUTE WS-JUROS ROUNDED = WS-SALDO * WS-TAXA
              COMPUTE WS-PARCELA = WS-AMORT + WS-JUROS
              COMPUTE WS-SALDO = WS-SALDO - WS-AMORT
              ADD WS-JUROS TO WS-TOTAL-JUROS
              ADD WS-AMORT TO WS-TOTAL-AMORT
              PERFORM MONTA-DETALHE
           END-PERFORM.

       CALCULA-PRICE.
           MOVE SPACES TO WS-LINHA
           MOVE "SISTEMA: PRICE" TO WS-LINHA
           PERFORM GRAVA-LINHA
           MOVE LINHA-CAB TO WS-LINHA
           PERFORM GRAVA-LINHA
           COMPUTE WS-UM-MAIS-I = 1 + WS-TAXA
           MOVE 1 TO WS-POTENCIA
           PERFORM VARYING WS-CONTA FROM 1 BY 1
                   UNTIL WS-CONTA > WS-PARCELAS
              COMPUTE WS-POTENCIA ROUNDED =
                      WS-POTENCIA * WS-UM-MAIS-I
           END-PERFORM
           COMPUTE WS-PARCELA ROUNDED =
                   WS-PRINCIPAL * (WS-TAXA * WS-POTENCIA)
                   / (WS-POTENCIA - 1)
           MOVE WS-PRINCIPAL TO WS-SALDO
           PERFORM VARYING WS-CONTA FROM 1 BY 1
                   UNTIL WS-CONTA > WS-PARCELAS
              COMPUTE WS-JUROS ROUNDED = WS-SALDO * WS-TAXA
              COMPUTE WS-AMORT = WS-PARCELA - WS-JUROS
              COMPUTE WS-SALDO = WS-SALDO - WS-AMORT
              ADD WS-JUROS TO WS-TOTAL-JUROS
              ADD WS-AMORT TO WS-TOTAL-AMORT
              PERFORM MONTA-DETALHE
           END-PERFORM.

       MONTA-DETALHE.
           MOVE WS-CONTA TO DET-PARC
           MOVE WS-AMORT TO DET-AMORT
           MOVE WS-JUROS TO DET-JUROS
           MOVE WS-PARCELA TO DET-PARCELA
           MOVE WS-SALDO TO DET-SALDO
           MOVE LINHA-DET TO WS-LINHA
           PERFORM GRAVA-LINHA.

       RODAPE.
           MOVE SPACES TO WS-LINHA
           PERFORM GRAVA-LINHA
           MOVE "TOTAL DE JUROS PAGOS:" TO LP-LABEL
           MOVE WS-TOTAL-JUROS TO LP-VALOR
           MOVE LINHA-P TO WS-LINHA
           PERFORM GRAVA-LINHA
           MOVE "TOTAL AMORTIZADO:" TO LP-LABEL
           MOVE WS-TOTAL-AMORT TO LP-VALOR
           MOVE LINHA-P TO WS-LINHA
           PERFORM GRAVA-LINHA.

       ERRO-SISTEMA.
           MOVE SPACES TO WS-LINHA
           MOVE "SISTEMA INVALIDO, USE P OU S" TO WS-LINHA
           PERFORM GRAVA-LINHA.

       GRAVA-LINHA.
           MOVE WS-LINHA TO REG-SAIDA
           WRITE REG-SAIDA
           DISPLAY WS-LINHA.
