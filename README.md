# Moneyfy

<p align="center">
  <img src="assets/icon/app_icon.png" width="120" alt="Moneyfy">
</p>

<p align="center">
  <strong>Controle simples das suas contas fixas.</strong>
</p>

<p align="center">
  Organize seus gastos mensais, acompanhe pagamentos e receba lembretes para nunca esquecer um vencimento.
</p>

---

## Sobre o Moneyfy

O **Moneyfy** é um aplicativo mobile desenvolvido para facilitar o controle de **gastos fixos mensais**.

A proposta é simples: você cadastra suas contas recorrentes, define os vencimentos e acompanha tudo em um único lugar.

O aplicativo foi pensado para ser **rápido, intuitivo e sem excesso de funcionalidades**, mantendo o foco no que realmente importa: saber o que precisa ser pago e o que já foi pago.

---

## Funcionalidades

### Dashboard

Tenha uma visão geral da sua situação financeira no mês:

* Total de gastos fixos
* Valor já pago
* Valor pendente
* Distribuição dos gastos por categoria
* Navegação entre diferentes meses

### Gastos fixos

Cadastre suas despesas recorrentes com informações como:

* Nome do gasto
* Valor
* Categoria
* Dia de vencimento
* Observações
* Status do pagamento

### Notificações personalizadas

Defina individualmente quando deseja ser lembrado de cada conta.

Você pode escolher receber a notificação:

* Alguns dias antes do vencimento
* No próprio dia do vencimento

Ao marcar uma conta como **paga**, o lembrete daquele mês é cancelado automaticamente.

### Gerenciamento

Na área de configurações é possível:

* Editar informações do usuário
* Visualizar todos os gastos
* Desativar gastos
* Excluir gastos
* Gerenciar despesas ativas e inativas

---

## Interface

O Moneyfy possui uma interface desenvolvida com foco em **simplicidade e facilidade de uso**, permitindo consultar e registrar informações financeiras rapidamente.

### Fluxo principal

```text
┌──────────────┐
│   Moneyfy    │
│              │
│  Dashboard   │
└──────┬───────┘
       │
       ▼
┌──────────────┐
│ Gastos Fixos │
└──────┬───────┘
       │
       ├── Adicionar gasto
       │
       ├── Marcar como pago
       │
       └── Configurar lembrete
```

---

## Tecnologias

O aplicativo foi desenvolvido utilizando:

* **Flutter**
* **Dart**
* **Riverpod**
* **SQLite**
* **SharedPreferences**
* **Flutter Local Notifications**
* **Material Design 3**

---

## Arquitetura

O projeto utiliza uma estrutura organizada por responsabilidades, separando:

* Interface
* Gerenciamento de estado
* Modelos
* Repositórios
* Banco de dados
* Serviços de notificação
* Componentes reutilizáveis

Essa organização facilita a manutenção e evolução do aplicativo.

---

## Privacidade

O Moneyfy foi projetado inicialmente com armazenamento **local**, sem necessidade de criar uma conta ou enviar os gastos para um servidor.

Os dados cadastrados permanecem no dispositivo utilizado pelo usuário.

---

## Download

Em breve, você poderá baixar e testar o aplicativo através do link abaixo:

**Baixar o Moneyfy**

> Substitua `COLOQUE_O_LINK_AQUI` pelo link do APK, Google Drive, GitHub Release ou outra plataforma onde o aplicativo estiver disponível.

---

## Roadmap

Funcionalidades que podem ser adicionadas futuramente:

* [ ] Categorias personalizadas
* [ ] Histórico de gastos
* [ ] Gráficos financeiros
* [ ] Calendário de vencimentos
* [ ] Backup dos dados
* [ ] Sincronização em nuvem
* [ ] Exportação de dados
* [ ] Widget para tela inicial
* [ ] Autenticação de usuário

---

## Objetivo

O Moneyfy foi desenvolvido como um projeto de **desenvolvimento mobile**, buscando aplicar na prática conceitos de Flutter, gerenciamento de estado, persistência local, notificações e construção de interfaces.

A ideia principal é transformar uma necessidade cotidiana em uma ferramenta simples e funcional.

---

## Autor

**Shayder**

Projeto desenvolvido para fins de estudo, prática e portfólio.

---

<p align="center">   <strong>Moneyfy</strong> — Controle suas contas. Não deixe seus vencimentos passarem. </p>
