# SharePoint-Recovery-Automation
Automação de recuperação de arquivos no SharePoint Online utilizando PowerShell, checkpoints e logs.
# SharePoint Recovery Automation

### Recuperação automatizada de documentos no SharePoint Online

## Sobre o projeto

Este repositório apresenta uma abordagem de automação para recuperação de documentos no Microsoft SharePoint Online, utilizando PowerShell e ferramentas de administração Microsoft 365.

O projeto foi inspirado em experiências reais de recuperação de grandes volumes de documentos em ambientes corporativos.

O objetivo é demonstrar técnicas para executar operações de recuperação com segurança, rastreabilidade e controle operacional.

## Tecnologias utilizadas

- Microsoft SharePoint Online
- PowerShell
- PnP PowerShell
- Microsoft 365
- Microsoft Graph API
- Microsoft Entra ID

## Funcionalidades e práticas

A solução aborda:

- Identificação e inventário de documentos excluídos.
- Consulta à lixeira do SharePoint Online.
- Processamento de grandes volumes de arquivos.
- Controle de execução por checkpoints.
- Registro detalhado de operações em logs.
- Tratamento de erros e conflitos.
- Validação dos resultados.
- Possibilidade de interromper e retomar processos controladamente.

## Segurança

A recuperação de documentos exige atenção especial à integridade dos dados.

Por isso, o projeto considera práticas como:

- Execução inicial em modo de simulação.
- Validação dos caminhos de origem e destino.
- Prevenção de sobrescrita de arquivos existentes.
- Registro de erros e operações realizadas.
- Utilização de permissões administrativas apropriadas.
- Proteção de credenciais e informações confidenciais.

## Aplicações práticas

A abordagem pode ser utilizada como referência para:

- Recuperação de documentos excluídos acidentalmente.
- Tratamento de incidentes envolvendo exclusões em massa.
- Administração de bibliotecas SharePoint.
- Auditoria e rastreabilidade de operações.
- Desenvolvimento de rotinas administrativas automatizadas.

## Objetivo do repositório

Compartilhar conhecimentos técnicos e boas práticas relacionados à administração e recuperação de dados no ecossistema Microsoft 365.

Os exemplos disponibilizados serão adaptados para fins educacionais e demonstração técnica, sem utilização de dados confidenciais de clientes.

## Autor

**Anderson Milo**

Profissional de Infraestrutura de TI e Microsoft 365, com mais de 20 anos de experiência em tecnologia.

[LinkedIn - Anderson Milo](https://www.linkedin.com/in/anderson-milo)
