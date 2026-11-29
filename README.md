# test-armazenagem-infra

Infra local do projeto **Armazenagem**: sobe o banco e as aplicações em containers, com GNU Make e Docker Compose, e traz a collection do Postman.

A documentação do projeto está no repositório [test-armazenagem-context](https://github.com/tiagoRobertoP/test-armazenagem-context).

## Pré-requisitos

- Docker com Docker Compose.
- GNU Make.
- Os repositórios clonados lado a lado, com estes nomes:

  ```
  armazenagem/
  ├── test-armazenagem-infra/       (este)
  └── test-armazenagem-back-java/
  ```

  O Compose constrói a imagem do back a partir da pasta vizinha.

## Subir

```
make up
```

O comando só termina quando o banco e a API estão prontos. Na primeira vez o build leva alguns minutos, porque baixa as dependências do back.

| Serviço | Endereço |
|---|---|
| API | http://localhost:8080/api/v1 |
| Documentação interativa (Swagger UI) | http://localhost:8080/swagger-ui.html |
| MySQL | `localhost:3306`, banco, usuário e senha `armazenagem` |

Para conferir:

```
curl http://localhost:8080/api/v1/compartimentos
```

## Comandos

| Comando | O que faz |
|---|---|
| `make help` | Lista os comandos |
| `make up` | Constrói as imagens, sobe tudo e espera ficar pronto |
| `make down` | Para e remove os containers; os dados do banco ficam |
| `make build` | Reconstrói as imagens |
| `make logs` | Acompanha os logs |
| `make ps` | Mostra o estado dos serviços |
| `make db` | Sobe apenas o MySQL, para rodar o back fora do Docker |
| `make clean` | Derruba tudo e **apaga os dados do banco** (e o cache do Maven usado pelo `test-back`) |
| `make test-back` | Roda os testes do back em um container Maven |
| `make test-api` | Roda a collection do Postman contra a API; exige banco limpo |

## Collection do Postman

Os arquivos estão em [postman/](postman/):

- `armazenagem.postman_collection.json`
- `armazenagem-local.postman_environment.json`, com a variável `baseUrl` apontando para `http://localhost:8080/api/v1`

No Postman, importe os dois, selecione o environment "Armazenagem - local" e rode a collection inteira. Ela tem quatro pastas, na ordem em que devem ser executadas:

1. **Ingredientes** — cadastrar, listar, detalhar, alterar, excluir.
2. **Compartimentos** — listar e detalhar.
3. **Movimentações** — entrada, saída e consulta do histórico com filtros e paginação.
4. **Regras de negócio** — uma requisição para cada erro: tipo incompatível, capacidade excedida, estoque insuficiente, troca de tipo no mesmo dia, dados inválidos, não encontrado, ingrediente duplicado e ingrediente em uso.

Cada requisição confere o status e, nos erros, o `codigo`. Os ids criados ficam em variáveis da collection.

A collection parte de um **banco limpo**: ela cadastra ingredientes com nomes fixos e confere totais, então a segunda execução seguida falha. Para rodar de novo:

```
make clean
make up
make test-api
```

`make test-api` executa a mesma collection com o Newman, em container, sem precisar do Postman instalado.

O cenário "outro tipo no dia seguinte" não está na collection porque depende da virada do dia. Ele é coberto pelos testes automatizados do back.

## Portas e credenciais

Tudo tem valor padrão, então o `.env` é opcional. Para mudar uma porta ou uma credencial:

```
copy .env.example .env
```

e edite o `.env`. Ele não é versionado. As credenciais padrão servem apenas para uso local.

## Ainda por vir

- Serviço do front (Nginx), na Etapa 1 do front.
