# Base de dados do Histórico Médico

O PostgreSQL guarda documentos importados de hospitais e laboratórios e os vínculos de acesso a cada documento.

| Tabela | Responsabilidade |
| --- | --- |
| `usuarios` | Conta, e-mail único sem distinção entre maiúsculas e minúsculas, hash da senha e status. |
| `pacientes` | Perfil do paciente, com CPF opcional e único quando informado. |
| `profissionais` | Perfil de médicos e outros profissionais, com registro de conselho quando aplicável. |
| `documentos_clinicos` | Linha do tempo do paciente, com tipo, data, origem e texto informado opcionalmente. |
| `anexos` | Arquivos do documento, com limite de 10 MiB por arquivo. |
| `compartilhamentos` | Permissão vigente de um profissional para consultar um documento específico. |

## Aplicar em um banco de desenvolvimento

Crie um banco PostgreSQL vazio chamado `historico_medico`. Na raiz do repositório, execute:

```sh
psql -X --dbname=historico_medico --single-transaction --set=ON_ERROR_STOP=1 --file=src/main/resources/db/migration/V1__modelo_inicial.sql
```

A migração deve ser aplicada uma vez. Enquanto o Maven não estiver configurado com uma ferramenta de migração, aplicar o SQL é um passo manual. Use dados fictícios durante o desenvolvimento.

## Contrato para o código Java

1. **Cadastro.** Normalize e valide e-mail e CPF. O banco protege a unicidade e o formato básico do CPF. O serviço valida os dígitos verificadores e grava apenas o hash da senha. Uma conta pode ter perfil de paciente, profissional ou ambos. O serviço define quem pode cadastrar um perfil profissional.
2. **Importação.** Grave o documento e seus anexos na mesma transação. Exija texto preenchido ou pelo menos um anexo antes de confirmar. O banco limita o tamanho de cada arquivo. A aplicação valida os formatos aceitos e o conteúdo antes de gravar.
3. **Consulta.** Autorize o paciente titular ou um profissional ativo com compartilhamento vigente, inclusive no download. Autorize somente o titular a conceder ou revogar o compartilhamento. Excluir a linha do compartilhamento revoga o acesso. A tabela registra as permissões atuais. A aplicação ainda precisa implementar a autorização e, se necessário, o histórico de concessões e revogações.
4. **Comparação.** Para exibir dois exames lado a lado, consulte os documentos do mesmo paciente e verifique a autorização para cada um. Salvar conclusões comparativas exige uma decisão de produto sobre autoria e edição.

Os arquivos ficam no PostgreSQL para permitir que o documento e seus anexos sejam gravados juntos nesta primeira versão. A lista da linha do tempo deve consultar apenas os metadados e carregar o arquivo quando ele for solicitado. A política de retenção e exclusão de registros clínicos ainda precisa ser definida antes do uso com dados reais.
