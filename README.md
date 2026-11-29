# test-armazenagem-infra

Infra local do projeto **Armazenagem**: sobe o banco e as aplicações em containers, com GNU Make e Docker Compose.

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

Na primeira vez o build leva alguns minutos, porque baixa as dependências do back.

| Serviço | Endereço |
|---|---|
| API | http://localhost:8080/api/v1 |
| MySQL | `localhost:3306`, banco, usuário e senha `armazenagem` |

Para conferir:

```
curl http://localhost:8080/api/v1/compartimentos
```

## Comandos

| Comando | O que faz |
|---|---|
| `make help` | Lista os comandos |
| `make up` | Constrói as imagens e sobe tudo em segundo plano |
| `make down` | Para e remove os containers; os dados do banco ficam |
| `make build` | Reconstrói as imagens |
| `make logs` | Acompanha os logs |
| `make ps` | Mostra o estado dos serviços |
| `make db` | Sobe apenas o MySQL, para rodar o back fora do Docker |
| `make clean` | Derruba tudo e **apaga os dados do banco** (e o cache do Maven usado pelo `test-back`) |
| `make test-back` | Roda os testes do back em um container Maven |

## Portas e credenciais

Tudo tem valor padrão, então o `.env` é opcional. Para mudar uma porta ou uma credencial:

```
copy .env.example .env
```

e edite o `.env`. Ele não é versionado. As credenciais padrão servem apenas para uso local.

## Ainda por vir

- Serviço do front (Nginx), na Etapa 1 do front.
- Collection do Postman, na Etapa 3 do back.
