# Lista de Compras

Aplicativo mobile em Flutter para criar e administrar uma lista de compras com valores e quantidades por item. A interface permite acompanhar totais conforme você marca os itens como comprados.

## Escopo do projeto

Lista de Compras oferece cadastro simples de itens (nome, quantidade e preço unitário), edição e exclusão, marcação de itens já adquiridos e um painel resumido dos valores envolvidos. Os dados ficam apenas no dispositivo, persistidos entre sessões.

## Funcionalidades

* Inclusão de itens com nome, quantidade e preço unitário
* Alternância de estado comprado pelo cartão ou caixa de seleção
* Edição dos dados dos itens
* Remoção com confirmação pelo diálogo
* Botão para limpar toda a lista (ação irreversível após confirmar)
* Resumo financeiro: total previsto, total já gasto nos itens comprados e valor remanescente
* Persistência automática nos dados armazenados localmente

## Capturas de tela

Arquivos em [screenshots/](screenshots/). Nomenclatura em kebab-case com prefixo numérico preserva uma ordem alinhada ao fluxo habitual de navegação.

Índice resumido:

| Ordem | Arquivo | Observação principal |
|:---:|:---|:---|
| 1 | `01-tela-principal-estado-vazio.jpeg` | Lista vazia e chamada ao primeiro cadastro |
| 2 | `02-formulario-adicionar-item.jpeg` | Bottom sheet de inclusão |
| 3 | `03-tela-principal-parcialmente-comprado.jpeg` | Item mix de pendentes e comprados |
| 4 | `04-tela-principal-todos-pendentes.jpeg` | Nenhum item marcado como comprado |
| 5 | `05-tela-principal-todos-comprados.jpeg` | Todos os itens tachados/comprados |
| 6 | `06-dialog-confirmacao-limpar-lista.jpeg` | Confirmação antes de limpar tudo |

<div align="center">

<table>
<tbody>
<tr>
<td align="center" valign="top" width="50%">
<img src="screenshots/01-tela-principal-estado-vazio.jpeg" alt="Tela principal com lista vazia" width="290"/>
<p><small>Lista vazia e FAB para adicionar o primeiro item.</small></p>
</td>
<td align="center" valign="top" width="50%">
<img src="screenshots/02-formulario-adicionar-item.jpeg" alt="Formulário Adicionar Item" width="290"/>
<p><small>Formulário do painel inferior antes de criar o item.</small></p>
</td>
</tr>
<tr>
<td align="center" valign="top" width="50%">
<img src="screenshots/03-tela-principal-parcialmente-comprado.jpeg" alt="Lista parcialmente comprada" width="290"/>
<p><small>Resumo financeiro atualizado após marcações.</small></p>
</td>
<td align="center" valign="top" width="50%">
<img src="screenshots/04-tela-principal-todos-pendentes.jpeg" alt="Todos os itens pendentes" width="290"/>
<p><small>Valor gasto zero enquanto nada foi marcado comprado.</small></p>
</td>
</tr>
<tr>
<td align="center" valign="top" width="50%">
<img src="screenshots/05-tela-principal-todos-comprados.jpeg" alt="Todos os itens marcados comprados" width="290"/>
<p><small>Fluxo onde todos os itens aparecem como adquiridos.</small></p>
</td>
<td align="center" valign="top" width="50%">
<img src="screenshots/06-dialog-confirmacao-limpar-lista.jpeg" alt="Diálogo Limpar lista" width="290"/>
<p><small>Passo obrigatório de confirmação para esvaziar a lista inteira.</small></p>
</td>
</tr>
</tbody>
</table>

</div>

## Stack tecnológica

| Tecnologia | Uso principal |
|------------|----------------|
| Flutter | UI multiplataforma |
| Dart (SDK compatível conforme `pubspec.yaml`) | Linguagem da aplicação |
| flutter_bloc | Estado reativo orientado a eventos |
| GetIt | Injeção de dependências |
| SharedPreferences | Armazenamento local por chaves e valores, com itens serializados |
| Freezed e json_serializable (desenvolvimento) | Estados, eventos e modelos gerados sob build_runner |

Outras bibliotecas relevantes: `dartz` para fluxos de erro/resultados, `equatable` para comparação de valores, `uuid` para identificadores.

## Instalação e execução

### Pré-requisitos

* Flutter instalado conforme SDK definido em `environment` do `pubspec.yaml` (^3.8.1 nesta versão)
* Dart incluso pelo Flutter
* Android Studio ou Visual Studio Code com suporte Flutter, conforme fluxo habitual de trabalho da equipe
* Emulador Android ou iOS, ou dispositivo físico configurado para depuração

### Passos

1. Clone o repositório e entre na pasta do projeto (ajuste URL e pasta conforme o remoto oficial).
2. Instale pacotes Dart/Flutter:

   ```bash
   flutter pub get
   ```

3. Gere código (Freezed, JSON, entre outros configurados pelo projeto):

   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

4. Execute o app:

   ```bash
   flutter run
   ```

## Uso básico

**Incluir item:** use o botão de adição na parte inferior, preencha nome, quantidade e preço unitário e confirme.

**Marcar como comprado:** toque no cartão ou no controle correspondente ao item; valores do resumo atualizam com base nos itens já comprados.

**Editar:** abra o fluxo pelo ícone de edição no item, altere os campos e salve.

**Excluir item:** utilize o ícone de exclusão e confirme no diálogo.

**Limpar lista:** comando na área superior; após confirmar não há recuperação pela aplicação. Revise antes de aceitar em listas grandes.

## Resumo financeiro e regras

O total previsto corresponde à soma de quantidade × preço unitário de todos os itens. O total gasto soma apenas itens marcados como comprados. O remanescente é a diferença entre o total previsto e o já gasto, refletindo o que falta financiar segundo o que ainda está pendente na lista.

## Persistência

O armazenamento é local através de **SharedPreferences**; não há sincronização com nuvem ou backend neste repositório. Limpeza de dados do aplicativo pelo sistema ou desinstalação remove o estado salvo no dispositivo.

## Testes

```bash
flutter test
```

## Documentação técnica detalhada

Arquitetura, decisões de design e fluxos mais profundos estão descritos em [docs/MANUAL.md](docs/MANUAL.md).

## Estrutura do código

Organização orientada por feature e ao padrão de camadas de Clean Architecture:

```
lib/
├── core/
├── features/
│   └── lista_de_compras/
│       ├── data/
│       ├── domain/
│       └── presentation/
└── main.dart
```

Camada `core`: utilitários, DI e elementos compartilhados entre features.

## Diretrizes de contribuição

1. Preserve a divisão entre `data`, `domain` e `presentation` dentro de cada feature.
2. Estado de telas relacionadas à lista deve passar pelo BLoC (flutter_bloc) e ficar consistente com as convenções já adotadas.
3. Novas operações devem respeitar o repositório e os casos de uso existentes onde fizer sentido, evitando lógica de negócio solta na camada de apresentação.
4. Coberturas de teste para fluxos novos ou alterações em regras de negócio são recomendadas.
5. Rode `dart format` / lints antes de abrir contribuições para manter o padrão do `analysis_options.yaml`.

## Licença

Projeto exemplo educativo em Flutter aplicando Clean Architecture; condições jurídicas específicas (se aplicáveis ao seu fork ou produto derivado) devem ser tratadas pela licença que o mantenedor oficial publicar no repositório.

## Créditos

Implementação: Aron Alvarenga.

**Versão declarada:** 1.0.0 (conferir `pubspec.yaml` por alterações pontuais de build.)

**Última revisão deste arquivo:** maio de 2026
