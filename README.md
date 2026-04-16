# API-сервис на Ruby on Rails с PostgreSQL и Docker.

## Стек

- Ruby on Rails
- PostgreSQL
- Docker / Docker Compose
- RSpec
- FactoryBot
- Swagger / Rswag
- Sorbet
- Standard

### Запуск проекта:
```bash
docker compose up -d
```

### Необходимо добавить .env переменную:
```ruby
AUTH_TOKEN_SALT
```

### Standard:
```bash
docker compose exec web bundle exec standardrb
```

### Sorbet/Tapioca:
```bash
docker compose exec web bundle exec srb tc
docker compose exec web bundle exec tapioca dsl
```
### Документация Swagger доступна по:
http://localhost:3000/api-docs

### Генерация документации:
```bash
docker compose exec web bin/rake rswag:specs:swaggerize
```

### Примечания:
- API реализован с versioning через /api/v1
- Токен авторизации студента возвращается в заголовке X-Auth-Token
- Токен используется для удаления студента
- Swagger-документация доступна через Rswag
