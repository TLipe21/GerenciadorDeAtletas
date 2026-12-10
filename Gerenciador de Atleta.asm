# ============================================================
# GERENCIADOR DE ATLETA E TREINOS
# Arquivo para RARS (RISC-V)
#
# Funcionalidades:
#   1. Cadastrar/atualizar um atleta
#   2. Consultar os dados do atleta
#   3. Registrar um treino (atividade + duracao em minutos)
#   4. Consultar o historico de treinos
#   5. Sair
#
# Persistencia em arquivos:
#   atleta.dat: nome (50 bytes), idade (4), peso (4), altura (4)
#   treinos.dat: registros repetidos de atividade (50) + duracao (4)
#
# Os arquivos .dat armazenam os dados em formato binario.
# Nao apague os arquivos .dat se quiser manter os dados salvos.
# ============================================================

.data

# ---------- Arquivos ----------
arquivo_atleta:     .asciz "atleta.dat"
arquivo_treinos:    .asciz "treinos.dat"

# ---------- Mensagens do menu ----------
msg_menu: .asciz "\n========== GERENCIADOR DE ATLETA E TREINOS ==========\n1 - Cadastrar/atualizar atleta\n2 - Consultar atleta\n3 - Registrar treino\n4 - Consultar historico de treinos\n5 - Sair\nEscolha uma opcao: "
msg_opcao_invalida: .asciz "\nOpcao invalida. Tente novamente.\n"
msg_saida:          .asciz "\nPrograma encerrado.\n"
msg_dados_carregados: .asciz "\nCadastro anterior do atleta carregado.\n"

# ---------- Mensagens do atleta ----------
msg_cadastro_atleta: .asciz "\n--- CADASTRO DO ATLETA ---\n"
msg_nome:            .asciz "Nome do atleta: "
msg_idade:           .asciz "Idade: "
msg_peso:            .asciz "Peso (use ponto para decimal, ex.: 70.5): "
msg_altura:          .asciz "Altura em metros (ex.: 1.75): "
msg_cadastro_ok:     .asciz "\nAtleta cadastrado e salvo com sucesso!\n"
msg_consulta_atleta: .asciz "\n--- DADOS DO ATLETA ---\n"
msg_nao_cadastrado:  .asciz "\nNenhum atleta cadastrado. Cadastre o atleta primeiro.\n"
rotulo_nome:         .asciz "Nome: "
rotulo_idade:        .asciz "Idade: "
rotulo_peso:         .asciz "Peso: "
rotulo_altura:       .asciz "Altura: "
msg_anos:            .asciz " anos\n"
msg_kg:              .asciz " kg\n"
msg_metros:          .asciz " m\n"

# ---------- Mensagens dos treinos ----------
msg_cadastro_treino: .asciz "\n--- REGISTRO DE TREINO ---\n"
msg_atividade:       .asciz "Nome da atividade (ex.: corrida, musculacao): "
msg_duracao:         .asciz "Duracao em minutos: "
msg_duracao_invalida: .asciz "A duracao deve ser maior que zero.\n"
msg_treino_ok:       .asciz "\nTreino registrado com sucesso!\n"
msg_historico:       .asciz "\n--- HISTORICO DE TREINOS ---\n"
msg_sem_treinos:     .asciz "Nenhum treino registrado ate o momento.\n"
rotulo_atividade:    .asciz "Atividade: "
rotulo_duracao:      .asciz "Duracao: "
msg_minutos:         .asciz " minutos\n"
msg_separador:       .asciz "------------------------------\n"

# ---------- Mensagens de erro ----------
msg_erro_arquivo:   .asciz "\nFalha ao abrir o arquivo. Retorno: "
msg_diretorio_atual: .asciz "\nDiretorio de trabalho do RARS: "
msg_erro_cwd:       .asciz "Nao foi possivel identificar o diretorio atual.\n"
msg_nova_linha:     .asciz "\n"
buffer_diretorio:   .space 256

# ---------- Dados do atleta ----------
nome_atleta:       .space 50
.align 2
idade:             .word 0
.align 2
peso:              .float 0.0
.align 2
altura:            .float 0.0
.align 2
atleta_cadastrado: .word 0

# ---------- Dados do treino ----------
nome_atividade: .space 50
.align 2
duracao:        .word 0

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
# Um treino possui nome da atividade e duracao em minutos.
# ============================================================
registrar_treino:
    addi sp, sp, -16
    sw ra, 12(sp)

    # Nao permite registrar treino antes de cadastrar/carregar atleta.
    la t0, atleta_cadastrado
    lw t1, 0(t0)
    beqz t1, treino_sem_atleta

    li a7, 4
    la a0, msg_cadastro_treino
    ecall

    # Le o nome da atividade.
    li a7, 4
    la a0, msg_atividade
    ecall

    li a7, 8
    la a0, nome_atividade
    li a1, 50
    ecall

# Garante que a duracao seja maior que zero.
ler_duracao:
    li a7, 4
    la a0, msg_duracao
    ecall

    li a7, 5
    ecall
    bgtz a0, duracao_valida

    li a7, 4
    la a0, msg_duracao_invalida
    ecall
    j ler_duracao

duracao_valida:
    la t0, duracao
    sw a0, 0(t0)

    # Acrescenta o novo registro ao arquivo de treinos.
    jal salvar_treino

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
# SALVAR TREINO EM treinos.dat
# Cada registro: nome_atividade[50] + duracao[4]
# A flag 9 abre o arquivo em modo append (acrescentar ao final).
# ============================================================
salvar_treino:
    li a7, 1024
    la a0, arquivo_treinos
    li a1, 9                  # append
    ecall

    blt a0, zero, erro_salvar_treino
    mv t0, a0

    # Escreve o nome da atividade (50 bytes).
    li a7, 64
    mv a0, t0
    la a1, nome_atividade
    li a2, 50
    ecall

    # Escreve a duracao (4 bytes).
    li a7, 64
    mv a0, t0
    la a1, duracao
    li a2, 4
    ecall

    # Fecha o arquivo.
    li a7, 57
    mv a0, t0
    ecall

    li a7, 4
    la a0, msg_treino_ok
    ecall
    jalr zero, 0(ra)

erro_salvar_treino:
    mv t4, a0
    li a7, 4
    la a0, msg_erro_arquivo
    ecall
    li a7, 1
    mv a0, t4
    ecall

    li a7, 4
    la a0, msg_diretorio_atual
    ecall
    li a7, 17
    la a0, buffer_diretorio
    li a1, 256
    ecall
    blt a0, zero, erro_cwd_treino
    li a7, 4
    la a0, buffer_diretorio
    ecall
    li a7, 4
    la a0, msg_nova_linha
    ecall
    jalr zero, 0(ra)

erro_cwd_treino:
    li a7, 4
    la a0, msg_erro_cwd
    ecall
    jalr zero, 0(ra)

# ============================================================
# LISTAR TODOS OS TREINOS SALVOS EM treinos.dat
# ============================================================
listar_treinos:
    li a7, 4
    la a0, msg_historico
    ecall

    # Garante que treinos.dat exista antes de abrir para leitura.
    li a7, 1024
    la a0, arquivo_treinos
    li a1, 9                  # append (cria se nao existir)
    ecall
    blt a0, zero, nenhum_treino
    li a7, 57
    ecall                     # fecha (a0 ja e o descritor)

    # Abre o arquivo para leitura.
    li a7, 1024
    la a0, arquivo_treinos
    li a1, 0                  # read
    ecall

    blt a0, zero, nenhum_treino
    mv t0, a0                 # descritor do arquivo
    li t1, 0                  # quantidade de registros lidos

ler_proximo_treino:
    # Tenta ler os 50 bytes do nome da atividade.
    li a7, 63
    mv a0, t0
    la a1, nome_atividade
    li a2, 50
    ecall

    # Se nao leu 50 bytes, chegou ao fim ou encontrou registro incompleto.
    li t2, 50
    bne a0, t2, fim_lista_treinos

    # Le os 4 bytes da duracao.
    li a7, 63
    mv a0, t0
    la a1, duracao
    li a2, 4
    ecall

    li t2, 4
    bne a0, t2, fim_lista_treinos

    # Exibe o registro.
    li a7, 4
    la a0, rotulo_atividade
    ecall

    li a7, 4
    la a0, nome_atividade
    ecall

    li a7, 4
    la a0, rotulo_duracao
    ecall

    la t3, duracao
    lw a0, 0(t3)
    li a7, 1
    ecall

    li a7, 4
    la a0, msg_minutos
    ecall

    li a7, 4
    la a0, msg_separador
    ecall

    addi t1, t1, 1
    j ler_proximo_treino

fim_lista_treinos:
    # Fecha o arquivo mesmo quando a leitura chega ao fim.
    li a7, 57
    mv a0, t0
    ecall

    bnez t1, fim_listar_treinos

nenhum_treino:
    li a7, 4
    la a0, msg_sem_treinos
    ecall

fim_listar_treinos:
    jalr zero, 0(ra)
