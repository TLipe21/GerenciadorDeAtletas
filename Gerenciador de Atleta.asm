# ============================================================
# GERENCIADOR DE ATLETA E TREINOS
# Arquivo para RARS (RISC-V)
#
# Funcionalidades:
#   1. Cadastrar/atualizar um atleta
#   2. Consultar os dados do atleta
#   3. Registrar treino de musculacao ou ciclismo
#   4. Consultar o historico de treinos
#   5. Sair
#
# Persistencia:
#   atleta.dat: nome (50) + idade (4) + peso (4) + altura (4)
#   treinos_v2.dat: registros identificados pelo tipo de atividade
#
# Tipos de registro em treinos_v2.dat:
#   1 = Musculacao: tipo(4) + nome_treino(50) + quantidade(4)
#       + repeticoes de nome_exercicio(50) + series(4)
#   2 = Ciclismo: tipo(4) + duracao(4) + quilometragem(float, 4)
# ============================================================

.data

# ---------- Arquivos ----------
arquivo_atleta:  .asciz "atleta.dat"
arquivo_treinos: .asciz "treinos_v2.dat"

# ---------- Mensagens do menu ----------
msg_menu: .asciz "\n========== GERENCIADOR DE ATLETA E TREINOS ==========\n1 - Cadastrar/atualizar atleta\n2 - Consultar atleta\n3 - Registrar treino\n4 - Consultar historico de treinos\n5 - Sair\nEscolha uma opcao: "
msg_opcao_invalida: .asciz "\nOpcao invalida. Tente novamente.\n"
msg_saida: .asciz "\nPrograma encerrado.\n"
msg_dados_carregados: .asciz "\nCadastro anterior do atleta carregado.\n"

# ---------- Mensagens do atleta ----------
msg_cadastro_atleta: .asciz "\n--- CADASTRO DO ATLETA ---\n"
msg_nome: .asciz "Nome do atleta: "
msg_idade: .asciz "Idade: "
msg_peso: .asciz "Peso (use ponto para decimal, ex.: 70.5): "
msg_altura: .asciz "Altura em metros (ex.: 1.75): "
msg_cadastro_ok: .asciz "\nAtleta cadastrado e salvo com sucesso!\n"
msg_consulta_atleta: .asciz "\n--- DADOS DO ATLETA ---\n"
msg_nao_cadastrado: .asciz "\nNenhum atleta cadastrado. Cadastre o atleta primeiro.\n"
rotulo_nome: .asciz "Nome: "
rotulo_idade: .asciz "Idade: "
rotulo_peso: .asciz "Peso: "
rotulo_altura: .asciz "Altura: "
msg_anos: .asciz " anos\n"
msg_kg: .asciz " kg\n"
msg_metros: .asciz " m\n"

# ---------- Mensagens dos treinos ----------
msg_cadastro_treino: .asciz "\n--- REGISTRO DE TREINO ---\n"
msg_tipo_atividade: .asciz "\n1 - Musculacao\n2 - Ciclismo\nEscolha a atividade: "
msg_nome_treino: .asciz "Nome do treino (ex.: Peitoral): "
msg_exercicio: .asciz "Nome do exercicio: "
msg_series: .asciz "Numero de series: "
msg_series_invalida: .asciz "O numero de series deve ser maior que zero.\n"
msg_continuar: .asciz "Deseja registrar outro exercicio? (1 - Sim / 0 - Nao): "
msg_limite_exercicios: .asciz "Limite de 10 exercicios atingido.\n"
msg_duracao: .asciz "Duracao em minutos: "
msg_duracao_invalida: .asciz "A duracao deve ser maior que zero.\n"
msg_quilometragem: .asciz "Quilometragem percorrida (km, ex.: 12.5): "
msg_treino_ok: .asciz "\nTreino registrado com sucesso!\n"
msg_historico: .asciz "\n--- HISTORICO DE TREINOS ---\n"
msg_sem_treinos: .asciz "Nenhum treino registrado ate o momento.\n"
msg_tipo_musculacao: .asciz "\nTipo: Musculacao\nTreino: "
msg_tipo_ciclismo: .asciz "\nTipo: Ciclismo\n"
rotulo_exercicio: .asciz "  Exercicio: "
rotulo_series: .asciz "  Series: "
rotulo_duracao: .asciz "Duracao: "
rotulo_quilometragem: .asciz "Quilometragem: "
msg_minutos: .asciz " minutos\n"
msg_km: .asciz " km\n"
msg_separador: .asciz "------------------------------\n"

# ---------- Mensagens de erro ----------
msg_erro_arquivo: .asciz "\nFalha ao abrir o arquivo. Retorno: "
msg_diretorio_atual: .asciz "\nDiretorio de trabalho do RARS: "
msg_erro_cwd: .asciz "Nao foi possivel identificar o diretorio atual.\n"
msg_nova_linha: .asciz "\n"
buffer_diretorio: .space 256

# ---------- Dados do atleta ----------
nome_atleta: .space 50
.align 2
idade: .word 0
.align 2
peso: .float 0.0
.align 2
altura: .float 0.0
.align 2
atleta_cadastrado: .word 0

# ---------- Dados dos treinos ----------
tipo_atividade: .word 0
nome_treino: .space 50
nome_exercicio: .space 50

# Vetor com espaco para 10 nomes de 50 bytes cada.
lista_exercicios: .space 500
.align 2

# Vetor com 10 inteiros (4 bytes por numero de series).
lista_series: .space 40
.align 2
quantidade_exercicios: .word 0

duracao: .word 0
.align 2
numero_series: .word 0
.align 2
quilometragem: .float 0.0

.text
.globl main

# ============================================================
# INICIO DO PROGRAMA
# ============================================================
main:
    # Tenta recuperar o cadastro salvo em atleta.dat.
    jal carregar_atleta

    la t0, atleta_cadastrado
    lw t1, 0(t0)
    beqz t1, menu_principal

    li a7, 4
    la a0, msg_dados_carregados
    ecall

# ============================================================
# MENU PRINCIPAL
# ============================================================
menu_principal:
    li a7, 4
    la a0, msg_menu
    ecall

    li a7, 5
    ecall
    mv t0, a0

    li t1, 1
    beq t0, t1, opcao_cadastrar_atleta

    li t1, 2
    beq t0, t1, opcao_consultar_atleta

    li t1, 3
    beq t0, t1, opcao_registrar_treino

    li t1, 4
    beq t0, t1, opcao_listar_treinos

    li t1, 5
    beq t0, t1, opcao_sair

    li a7, 4
    la a0, msg_opcao_invalida
    ecall
    j menu_principal

opcao_cadastrar_atleta:
    jal cadastrar_atleta
    j menu_principal

opcao_consultar_atleta:
    jal consultar_atleta
    j menu_principal

opcao_registrar_treino:
    jal registrar_treino
    j menu_principal

opcao_listar_treinos:
    jal listar_treinos
    j menu_principal

opcao_sair:
    li a7, 4
    la a0, msg_saida
    ecall
    li a7, 10
    ecall

# ============================================================
# CARREGAR ATLETA DE atleta.dat
# Executada automaticamente quando o programa inicia.
# ============================================================
carregar_atleta:
    # Comeca considerando que nao existe cadastro carregado.
    la t0, atleta_cadastrado
    sw zero, 0(t0)

    # Garante que atleta.dat exista (abre em append, que cria o arquivo se
    # ele nao existir, e fecha). Isso evita tentar abrir para leitura um
    # arquivo inexistente, o que faz o RARS recusar aberturas seguintes.
    li a7, 1024
    la a0, arquivo_atleta
    li a1, 9                  # append (cria se nao existir)
    ecall
    blt a0, zero, fim_carregar_atleta
    li a7, 57
    ecall                     # fecha (a0 ja e o descritor)

    # Abre o arquivo para leitura.
    li a7, 1024
    la a0, arquivo_atleta
    li a1, 0                  # read
    ecall

    # Se o arquivo nao existir ou nao puder ser aberto, retorna.
    blt a0, zero, fim_carregar_atleta
    mv t0, a0                 # descritor do arquivo

    # Le o nome (50 bytes).
    li a7, 63
    mv a0, t0
    la a1, nome_atleta
    li a2, 50
    ecall
    li t1, 50
    bne a0, t1, arquivo_atleta_incompleto

    # Le a idade (4 bytes).
    li a7, 63
    mv a0, t0
    la a1, idade
    li a2, 4
    ecall
    li t1, 4
    bne a0, t1, arquivo_atleta_incompleto

    # Le o peso (4 bytes).
    li a7, 63
    mv a0, t0
    la a1, peso
    li a2, 4
    ecall
    li t1, 4
    bne a0, t1, arquivo_atleta_incompleto

    # Le a altura (4 bytes).
    li a7, 63
    mv a0, t0
    la a1, altura
    li a2, 4
    ecall
    li t1, 4
    bne a0, t1, arquivo_atleta_incompleto

    # Fecha o arquivo e marca que existe atleta cadastrado.
    li a7, 57
    mv a0, t0
    ecall

    la t0, atleta_cadastrado
    li t1, 1
    sw t1, 0(t0)
    jalr zero, 0(ra)

arquivo_atleta_incompleto:
    # Evita considerar valido um arquivo que nao possui todos os campos.
    li a7, 57
    mv a0, t0
    ecall

fim_carregar_atleta:
    jalr zero, 0(ra)

# ============================================================
# CADASTRAR OU ATUALIZAR ATLETA
# ============================================================
cadastrar_atleta:
    # Guarda o endereco de retorno porque esta rotina chama salvar_atleta.
    addi sp, sp, -16
    sw ra, 12(sp)

    li a7, 4
    la a0, msg_cadastro_atleta
    ecall

    # Le o nome.
    li a7, 4
    la a0, msg_nome
    ecall

    li a7, 8
    la a0, nome_atleta
    li a1, 50
    ecall

    # Le a idade.
    li a7, 4
    la a0, msg_idade
    ecall

    li a7, 5
    ecall
    la t0, idade
    sw a0, 0(t0)

    # Le o peso.
    li a7, 4
    la a0, msg_peso
    ecall

    li a7, 6
    ecall
    la t0, peso
    fsw fa0, 0(t0)

    # Le a altura.
    li a7, 4
    la a0, msg_altura
    ecall

    li a7, 6
    ecall
    la t0, altura
    fsw fa0, 0(t0)
    
    la t0, atleta_cadastrado
    li t1, 1
    sw t1, 0(t0)

    # Salva os dados do atleta no arquivo.
    jal salvar_atleta

    lw ra, 12(sp)
    addi sp, sp, 16
    jalr zero, 0(ra)

# ============================================================
# SALVAR ATLETA EM atleta.dat
# Formato: nome[50] + idade[4] + peso[4] + altura[4]
# A flag 1 abre o arquivo para escrita, substituindo o conteudo.
# ============================================================
salvar_atleta:
    li a7, 1024
    la a0, arquivo_atleta
    li a1, 1                  # write
    ecall
    
    blt a0, zero, erro_salvar_atleta
    mv t0, a0                 # descritor do arquivo

    # Escreve o nome (50 bytes).
    li a7, 64
    mv a0, t0
    la a1, nome_atleta
    li a2, 50
    ecall

    # Escreve a idade (4 bytes).
    li a7, 64
    mv a0, t0
    la a1, idade
    li a2, 4
    ecall

    # Escreve o peso (4 bytes).
    li a7, 64
    mv a0, t0
    la a1, peso
    li a2, 4
    ecall

    # Escreve a altura (4 bytes).
    li a7, 64
    mv a0, t0
    la a1, altura
    li a2, 4
    ecall

    # Fecha o arquivo.
    li a7, 57
    mv a0, t0
    ecall

    la t0, atleta_cadastrado
    li t1, 1
    sw t1, 0(t0)

    li a7, 4
    la a0, msg_cadastro_ok
    ecall
    jalr zero, 0(ra)

erro_salvar_atleta:
    # Guarda o codigo retornado pela abertura (normalmente -1).
    mv t4, a0
    li a7, 4
    la a0, msg_erro_arquivo
    ecall
    li a7, 1
    mv a0, t4
    ecall

    # Mostra a pasta em que o RARS esta tentando criar atleta.dat.
    li a7, 4
    la a0, msg_diretorio_atual
    ecall
    li a7, 17
    la a0, buffer_diretorio
    li a1, 256
    ecall
    blt a0, zero, erro_cwd_atleta
    li a7, 4
    la a0, buffer_diretorio
    ecall
    li a7, 4
    la a0, msg_nova_linha
    ecall
    jalr zero, 0(ra)

erro_cwd_atleta:
    li a7, 4
    la a0, msg_erro_cwd
    ecall
    jalr zero, 0(ra)

# ============================================================
# CONSULTAR ATLETA
# ============================================================
consultar_atleta:
    la t0, atleta_cadastrado
    lw t1, 0(t0)
    beqz t1, atleta_nao_cadastrado

    li a7, 4
    la a0, msg_consulta_atleta
    ecall

    # Nome.
    li a7, 4
    la a0, rotulo_nome
    ecall
    li a7, 4
    la a0, nome_atleta
    ecall

    # Idade.
    li a7, 4
    la a0, rotulo_idade
    ecall
    la t0, idade
    lw a0, 0(t0)
    li a7, 1
    ecall
    li a7, 4
    la a0, msg_anos
    ecall

    # Peso.
    li a7, 4
    la a0, rotulo_peso
    ecall
    la t0, peso
    flw fa0, 0(t0)
    li a7, 2
    ecall
    li a7, 4
    la a0, msg_kg
    ecall

    # Altura.
    li a7, 4
    la a0, rotulo_altura
    ecall
    la t0, altura
    flw fa0, 0(t0)
    li a7, 2
    ecall
    li a7, 4
    la a0, msg_metros
    ecall
    jalr zero, 0(ra)

atleta_nao_cadastrado:
    li a7, 4
    la a0, msg_nao_cadastrado
    ecall
    jalr zero, 0(ra)

# ============================================================
# REGISTRAR TREINO
# O usuario escolhe musculacao ou ciclismo.
# ============================================================
registrar_treino:
    addi sp, sp, -16
    sw ra, 12(sp)

    # Exige que exista um atleta cadastrado.
    la t0, atleta_cadastrado
    lw t1, 0(t0)
    beqz t1, treino_sem_atleta

    li a7, 4
    la a0, msg_cadastro_treino
    ecall

escolher_modalidade:
    li a7, 4
    la a0, msg_tipo_atividade
    ecall

    li a7, 5
    ecall
    mv t0, a0

    li t1, 1
    beq t0, t1, chamar_registro_musculacao

    li t1, 2
    beq t0, t1, chamar_registro_ciclismo

    li a7, 4
    la a0, msg_opcao_invalida
    ecall
    j escolher_modalidade

chamar_registro_musculacao:
    jal registrar_musculacao
    j fim_registrar_treino

chamar_registro_ciclismo:
    jal registrar_ciclismo
    j fim_registrar_treino

treino_sem_atleta:
    li a7, 4
    la a0, msg_nao_cadastrado
    ecall

fim_registrar_treino:
    lw ra, 12(sp)
    addi sp, sp, 16
    jalr zero, 0(ra)

# ============================================================
# REGISTRAR MUSCULACAO
# Um treino pode conter ate 10 exercicios.
# Cada exercicio tem nome (50 bytes) e numero de series (4 bytes).
# ============================================================
registrar_musculacao:
    addi sp, sp, -16
    sw ra, 12(sp)

    # Tipo 1 identifica musculacao no arquivo.
    la t0, tipo_atividade
    li t1, 1
    sw t1, 0(t0)

    # Novo treino: comeca com zero exercicios cadastrados.
    la t0, quantidade_exercicios
    sw zero, 0(t0)

    # Limpa o campo do nome do treino para evitar sobras de um cadastro anterior.
    la t0, nome_treino
    li t1, 50
limpar_nome_treino:
    sb zero, 0(t0)
    addi t0, t0, 1
    addi t1, t1, -1
    bnez t1, limpar_nome_treino

    li a7, 4
    la a0, msg_nome_treino
    ecall

    li a7, 8
    la a0, nome_treino
    li a1, 50
    ecall

# ---------- Cadastro repetido dos exercicios ----------
ler_exercicio:
    # O numero de exercicios cadastrados e o indice da proxima posicao.
    la t0, quantidade_exercicios
    lw t1, 0(t0)

    # Impede ultrapassar a capacidade dos vetores.
    li t2, 10
    bge t1, t2, limite_exercicios

    # Calcula deslocamento: indice * 50 bytes.
    # 50 = 32 + 16 + 2.
    slli t3, t1, 5
    slli t4, t1, 4
    add t3, t3, t4
    slli t4, t1, 1
    add t3, t3, t4

    # Endereco da posicao do nome no vetor.
    la t2, lista_exercicios
    add t2, t2, t3

    # Zera os 50 bytes da posicao antes de receber o texto.
    mv t5, t2
    li t6, 50
limpar_slot_exercicio:
    sb zero, 0(t5)
    addi t5, t5, 1
    addi t6, t6, -1
    bnez t6, limpar_slot_exercicio

    li a7, 4
    la a0, msg_exercicio
    ecall

    li a7, 8
    mv a0, t2
    li a1, 50
    ecall

# ---------- Leitura e validacao das series ----------
ler_series:
    li a7, 4
    la a0, msg_series
    ecall

    li a7, 5
    ecall
    bgtz a0, series_valida

    li a7, 4
    la a0, msg_series_invalida
    ecall
    j ler_series

series_valida:
    # Recalcula o indice atual e guarda as series na posicao correspondente.
    la t0, quantidade_exercicios
    lw t1, 0(t0)
    slli t3, t1, 2             # indice * 4 bytes
    la t2, lista_series
    add t2, t2, t3
    sw a0, 0(t2)

    # Atualiza a quantidade de exercicios cadastrados.
    addi t1, t1, 1
    sw t1, 0(t0)

perguntar_outro_exercicio:
    li a7, 4
    la a0, msg_continuar
    ecall

    li a7, 5
    ecall

    li t1, 1
    beq a0, t1, ler_exercicio

    li t1, 0
    beq a0, t1, finalizar_musculacao

    li a7, 4
    la a0, msg_opcao_invalida
    ecall
    j perguntar_outro_exercicio

limite_exercicios:
    li a7, 4
    la a0, msg_limite_exercicios
    ecall

finalizar_musculacao:
    jal salvar_musculacao

    lw ra, 12(sp)
    addi sp, sp, 16
    jalr zero, 0(ra)

# ============================================================
# REGISTRAR CICLISMO
# Ciclismo possui duracao em minutos e quilometragem em km.
# ============================================================
registrar_ciclismo:
    addi sp, sp, -16
    sw ra, 12(sp)

    # Tipo 2 identifica ciclismo no arquivo.
    la t0, tipo_atividade
    li t1, 2
    sw t1, 0(t0)

ler_duracao_ciclismo:
    li a7, 4
    la a0, msg_duracao
    ecall

    li a7, 5
    ecall
    bgtz a0, duracao_ciclismo_valida

    li a7, 4
    la a0, msg_duracao_invalida
    ecall
    j ler_duracao_ciclismo

duracao_ciclismo_valida:
    la t0, duracao
    sw a0, 0(t0)

    li a7, 4
    la a0, msg_quilometragem
    ecall

    # Syscall 6 le um float e devolve o valor em fa0.
    li a7, 6
    ecall
    la t0, quilometragem
    fsw fa0, 0(t0)

    jal salvar_ciclismo

    lw ra, 12(sp)
    addi sp, sp, 16
    jalr zero, 0(ra)

# ============================================================
# SALVAR MUSCULACAO EM treinos_v2.dat
# Formato: tipo(4) + nome_treino(50) + quantidade(4)
#          + [nome_exercicio(50) + series(4)] para cada exercicio.
# ============================================================
salvar_musculacao:
    addi sp, sp, -32
    sw ra, 28(sp)
    sw s0, 24(sp)
    sw s1, 20(sp)
    sw s2, 16(sp)

    li a7, 1024
    la a0, arquivo_treinos
    li a1, 9                  # append
    ecall
    blt a0, zero, erro_abrir_musculacao
    mv s0, a0                 # descritor do arquivo

    # Grava o tipo de atividade.
    li a7, 64
    mv a0, s0
    la a1, tipo_atividade
    li a2, 4
    ecall

    # Grava o nome do treino.
    li a7, 64
    mv a0, s0
    la a1, nome_treino
    li a2, 50
    ecall

    # Grava a quantidade de exercicios.
    la t0, quantidade_exercicios
    lw s2, 0(t0)
    li a7, 64
    mv a0, s0
    la a1, quantidade_exercicios
    li a2, 4
    ecall

    li s1, 0                 # indice do exercicio atual

grava_proximo_exercicio:
    bge s1, s2, fim_gravacao_musculacao

    # Calcula indice * 50 e grava o nome.
    slli t3, s1, 5
    slli t4, s1, 4
    add t3, t3, t4
    slli t4, s1, 1
    add t3, t3, t4

    li a7, 64
    mv a0, s0
    la a1, lista_exercicios
    add a1, a1, t3
    li a2, 50
    ecall

    # Calcula indice * 4 e grava o numero de series.
    slli t3, s1, 2
    li a7, 64
    mv a0, s0
    la a1, lista_series
    add a1, a1, t3
    li a2, 4
    ecall

    addi s1, s1, 1
    j grava_proximo_exercicio

fim_gravacao_musculacao:
    li a7, 57
    mv a0, s0
    ecall

    li a7, 4
    la a0, msg_treino_ok
    ecall
    j restaurar_salvar_musculacao

erro_abrir_musculacao:
    mv t5, a0
    li a7, 4
    la a0, msg_erro_arquivo
    ecall
    li a7, 1
    mv a0, t5
    ecall

restaurar_salvar_musculacao:
    lw s2, 16(sp)
    lw s1, 20(sp)
    lw s0, 24(sp)
    lw ra, 28(sp)
    addi sp, sp, 32
    jalr zero, 0(ra)

# ============================================================
# SALVAR CICLISMO EM treinos_v2.dat
# Formato: tipo(4) + duracao(4) + quilometragem(float, 4).
# ============================================================
salvar_ciclismo:
    addi sp, sp, -16
    sw ra, 12(sp)
    sw s0, 8(sp)

    li a7, 1024
    la a0, arquivo_treinos
    li a1, 9                  # append
    ecall
    blt a0, zero, erro_abrir_ciclismo
    mv s0, a0

    # Grava tipo.
    li a7, 64
    mv a0, s0
    la a1, tipo_atividade
    li a2, 4
    ecall

    # Grava duracao.
    li a7, 64
    mv a0, s0
    la a1, duracao
    li a2, 4
    ecall

    # Grava quilometragem (float ocupa 4 bytes).
    li a7, 64
    mv a0, s0
    la a1, quilometragem
    li a2, 4
    ecall

    li a7, 57
    mv a0, s0
    ecall

    li a7, 4
    la a0, msg_treino_ok
    ecall
    j restaurar_salvar_ciclismo

erro_abrir_ciclismo:
    mv t5, a0
    li a7, 4
    la a0, msg_erro_arquivo
    ecall
    li a7, 1
    mv a0, t5
    ecall

restaurar_salvar_ciclismo:
    lw s0, 8(sp)
    lw ra, 12(sp)
    addi sp, sp, 16
    jalr zero, 0(ra)

# ============================================================
# LISTAR TODOS OS TREINOS SALVOS EM treinos_v2.dat
# Le o tipo para identificar o formato de cada registro.
# ============================================================
listar_treinos:
    addi sp, sp, -32
    sw ra, 28(sp)
    sw s0, 24(sp)
    sw s1, 20(sp)
    sw s2, 16(sp)
    sw s3, 12(sp)

    li a7, 4
    la a0, msg_historico
    ecall

    # Garante que o arquivo exista antes de abrir para leitura.
    li a7, 1024
    la a0, arquivo_treinos
    li a1, 9                  # append: cria se ainda nao existir
    ecall
    blt a0, zero, historico_vazio
    mv t0, a0
    li a7, 57
    mv a0, t0
    ecall

    # Abre o arquivo para leitura.
    li a7, 1024
    la a0, arquivo_treinos
    li a1, 0                  # read
    ecall
    blt a0, zero, historico_vazio
    mv s0, a0                 # descritor
    li s3, 0                  # indica se algum registro foi exibido

ler_proximo_registro:
    # Todo registro comeca com o campo tipo (4 bytes).
    li a7, 63
    mv a0, s0
    la a1, tipo_atividade
    li a2, 4
    ecall
    li t0, 4
    bne a0, t0, fim_leitura_historico

    la t0, tipo_atividade
    lw t0, 0(t0)
    li t1, 1
    beq t0, t1, ler_registro_musculacao
    li t1, 2
    beq t0, t1, ler_registro_ciclismo
    j fim_leitura_historico

# ---------- Leitura de um registro de musculacao ----------
ler_registro_musculacao:
    # Le o nome do treino.
    li a7, 63
    mv a0, s0
    la a1, nome_treino
    li a2, 50
    ecall
    li t0, 50
    bne a0, t0, fim_leitura_historico

    # Le a quantidade de exercicios.
    li a7, 63
    mv a0, s0
    la a1, quantidade_exercicios
    li a2, 4
    ecall
    li t0, 4
    bne a0, t0, fim_leitura_historico

    la t0, quantidade_exercicios
    lw s2, 0(t0)
    li s1, 0

    li a7, 4
    la a0, msg_tipo_musculacao
    ecall
    li a7, 4
    la a0, nome_treino
    ecall

ler_exercicios_historico:
    bge s1, s2, fim_registro_musculacao

    # Le o nome do exercicio.
    li a7, 63
    mv a0, s0
    la a1, nome_exercicio
    li a2, 50
    ecall
    li t0, 50
    bne a0, t0, fim_leitura_historico

    # Le o numero de series.
    li a7, 63
    mv a0, s0
    la a1, numero_series
    li a2, 4
    ecall
    li t0, 4
    bne a0, t0, fim_leitura_historico

    # Exibe exercicio e series.
    li a7, 4
    la a0, rotulo_exercicio
    ecall
    li a7, 4
    la a0, nome_exercicio
    ecall

    li a7, 4
    la a0, rotulo_series
    ecall
    la t0, numero_series
    lw a0, 0(t0)
    li a7, 1
    ecall
    li a7, 4
    la a0, msg_nova_linha
    ecall

    addi s1, s1, 1
    j ler_exercicios_historico

fim_registro_musculacao:
    li s3, 1
    li a7, 4
    la a0, msg_separador
    ecall
    j ler_proximo_registro

# ---------- Leitura de um registro de ciclismo ----------
ler_registro_ciclismo:
    # Le a duracao.
    li a7, 63
    mv a0, s0
    la a1, duracao
    li a2, 4
    ecall
    li t0, 4
    bne a0, t0, fim_leitura_historico

    # Le a quilometragem.
    li a7, 63
    mv a0, s0
    la a1, quilometragem
    li a2, 4
    ecall
    li t0, 4
    bne a0, t0, fim_leitura_historico

    li s3, 1
    li a7, 4
    la a0, msg_tipo_ciclismo
    ecall

    li a7, 4
    la a0, rotulo_duracao
    ecall
    la t0, duracao
    lw a0, 0(t0)
    li a7, 1
    ecall
    li a7, 4
    la a0, msg_minutos
    ecall

    li a7, 4
    la a0, rotulo_quilometragem
    ecall
    la t0, quilometragem
    flw fa0, 0(t0)
    li a7, 2
    ecall
    li a7, 4
    la a0, msg_km
    ecall

    li a7, 4
    la a0, msg_separador
    ecall
    j ler_proximo_registro

fim_leitura_historico:
    li a7, 57
    mv a0, s0
    ecall

    bnez s3, finalizar_lista_treinos

historico_vazio:
    li a7, 4
    la a0, msg_sem_treinos
    ecall

finalizar_lista_treinos:
    lw s3, 12(sp)
    lw s2, 16(sp)
    lw s1, 20(sp)
    lw s0, 24(sp)
    lw ra, 28(sp)
    addi sp, sp, 32
    jalr zero, 0(ra)