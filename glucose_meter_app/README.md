# Glucose Meter App

Aplicativo Flutter para registrar e acompanhar medições de glicemia de forma simples e organizada.

> **Aviso importante:** este projeto tem finalidade demonstrativa e educacional. Ele não substitui orientação médica, acompanhamento profissional ou dispositivos médicos certificados.

## Visão geral

O **Glucose Meter App** oferece uma interface mobile para cadastrar leituras de glicose, consultar o histórico de registros e acompanhar indicadores básicos, como a última medição e a média das leituras cadastradas.

As informações são mantidas somente em memória durante a execução do aplicativo. Ao fechá-lo ou reiniciá-lo, os registros retornam aos dados iniciais de demonstração.

## Funcionalidades

- Registro de medições em `mg/dL`;
- Classificação do contexto da medição:
  - Jejum;
  - Antes da refeição;
  - Após a refeição;
  - Antes de dormir;
- Seleção de data e horário para cada leitura;
- Campo opcional para observações;
- Exibição da última leitura registrada;
- Cálculo da média das medições atuais;
- Histórico de leituras;
- Edição e exclusão de registros;
- Validação para valores entre **20 e 600 mg/dL**;
- Indicador visual de status para leituras baixas, dentro da faixa e altas.

## Critério de status implementado

| Faixa da leitura | Status exibido |
| --- | --- |
| Abaixo de 70 mg/dL | Baixa |
| Entre 70 e 140 mg/dL | Dentro da faixa |
| Acima de 140 mg/dL | Alta |

Esses limites são regras simplificadas da interface e não devem ser usados como diagnóstico ou referência clínica individual.

## Tecnologias

- [Flutter](https://flutter.dev/)
- [Dart](https://dart.dev/)
- Material Design 3

## Estrutura do projeto

```text
glucose_meter_app/
├── android/                 # Configurações nativas para Android
├── lib/
│   └── main.dart            # Aplicação, modelos, tela e formulários
├── test/
│   └── widget_test.dart     # Teste de interface inicial
├── pubspec.yaml             # Dependências e configurações do projeto
└── README.md                # Documentação do projeto
```

## Como executar

### Pré-requisitos

- Flutter SDK instalado e configurado;
- Um emulador Android/iOS ou dispositivo físico conectado;
- IDE compatível, como Android Studio ou Visual Studio Code.

### Instalação

No diretório do projeto, execute:

```bash
flutter pub get
flutter run
```

## Testes e análise estática

Para executar o teste disponível:

```bash
flutter test
```

Para verificar recomendações e possíveis problemas no código:

```bash
flutter analyze
```

## Próximas evoluções sugeridas

- Persistir os registros localmente com SQLite, Hive ou SharedPreferences;
- Adicionar gráficos de evolução diária, semanal e mensal;
- Permitir filtros por período e contexto da medição;
- Implementar exportação de histórico em PDF ou CSV;
- Criar autenticação e sincronização segura em nuvem;
- Internacionalizar a interface para português;
- Incluir configurações de metas personalizadas somente com orientação profissional adequada.

## Licença

Este repositório não possui uma licença definida. Caso seja distribuído ou reutilizado, recomenda-se adicionar um arquivo de licença apropriado.
