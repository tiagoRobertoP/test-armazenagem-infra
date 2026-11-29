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
  ├── test-armazenagem-back-java/
  └── test-armazenagem-front/
  ```

  O Compose constrói as imagens do back e do front a partir das pastas vizinhas.

## Subir

```
make up
```

O comando só termina quando o banco, a API e o front estão prontos. Na primeira vez o build leva alguns minutos, porque baixa as dependências do back e do front.

| Serviço | Endereço |
|---|---|
| Aplicação (front) | http://localhost:8081 |
| API | http://localhost:8080/api/v1 |
| Documentação interativa (Swagger UI) | http://localhost:8080/swagger-ui.html |
| MySQL | `localhost:3306`, banco, usuário e senha `armazenagem` |

O front é servido por um Nginx que também encaminha `/api` para a API. Por isso a aplicação funciona abrindo só `http://localhost:8081`, e `http://localhost:8081/api/v1/...` responde o mesmo que a porta 8080.

Para conferir:

```
curl http://localhost:8080/api/v1/compartimentos
curl http://localhost:8081/api/v1/compartimentos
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
| `make clean` | Derruba tudo e **apaga os dados do banco** (e os caches usados pelo `test-back` e pelo `test-front`) |
| `make test-back` | Roda os testes do back em um container Maven |
| `make test-api` | Roda a collection do Postman contra a API; exige banco limpo |
| `make test-front` | Roda os testes do front em um container Node |

## Collection do Postman

Os arquivos estão em [postman/](postman/):

- `armazenagem.postman_collection.json`
- `armazenagem-local.postman_environment.json`, com a variável `baseUrl` apontando para `http://localhost:8080/api/v1`

No Postman, importe os dois, selecione o environment "Armazenagem - local" e rode a collection inteira. Ela tem cinco pastas, na ordem em que devem ser executadas:

1. **Ingredientes** — cadastrar, listar, detalhar, alterar, excluir.
2. **Compartimentos** — listar e detalhar.
3. **Movimentações** — entrada, saída e consulta do histórico com filtros, período e paginação.
4. **Regras de negócio** — uma requisição para cada erro: tipo incompatível, capacidade excedida nos três tipos (600 kg, 500 L e 400 kg), estoque insuficiente, troca de tipo no mesmo dia, dados inválidos, não encontrado, ingrediente duplicado e ingrediente em uso.
5. **Endpoints Esperados** — só o que o enunciado do teste pede, uma requisição por item: cadastro, consulta e movimentação de ingredientes, os 5 compartimentos, o histórico com os dados exigidos e os erros 400 por violação de tipo e de capacidade. A descrição de cada requisição cita o trecho do enunciado que ela atende.

Cada requisição confere o status e, nos erros, o `codigo`. Os ids criados ficam em variáveis da collection.

As pastas 1 a 4 partem de um **banco limpo**: cadastram ingredientes com nomes fixos e conferem totais, então a segunda execução seguida falha. A pasta 5 não tem essa restrição: usa nomes diferentes a cada execução e só o compartimento C4, e pode ser rodada sozinha quantas vezes for preciso, inclusive sobre um banco com dados.

Para rodar a collection inteira de novo:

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
