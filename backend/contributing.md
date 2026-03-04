# Guia de Contribuição Backend

## PSR-12 e Pint Laravel

Exigimos formatação uniforme de escopo PHP. 
Antes de abrir o MR, todos os desenvolvedores devem rodar o formatter universal *Laravel Pint*:

```bash
./vendor/bin/pint
```

Isso garante adequação à PSR-12 unificada, lint nas variáveis tipadas rigidamente.

## Tipagem (Type Hint & Return strict)

Desde `8.x` exigimos que funções sigam o model:
```php
public function callback(Request $request): User|null
```
Sempre especifique os Return Types em features novas visando simplificação da leitura no Intelephense / SAST.
