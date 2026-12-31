# removels — Remoção da Ilha Norte (Las Venturas) para MTA:SA 1.6

Resource client-side para **Multi Theft Auto: San Andreas (MTA:SA 1.6+)** que remove completamente toda a **Ilha Norte** do mapa original do GTA:SA — incluindo **Las Venturas**, **Bone County (Deserto)**, **Tierra Robada**, **Bayside** e todas as **pontes de acesso** — e preenche a área inteira com **água contínua no nível do mar (`Z = 0`)**.

O restante do mapa (**Los Santos, Red County, Flint County, Whetstone e San Fierro**) permanece 100% intacto, sem paredões cortados, sem buracos no mar e sem água flutuando no ar.

---

## O que este resource faz

### 1. Remoção precisa da Ilha Norte e pontes
Todos os dados foram extraídos diretamente dos arquivos originais do GTA:SA (IPLs de texto, IPLs binários do `gta3.img` e `water.dat`):

- **Regiões removidas (15.031 objetos exteriores e LODs):**
  - **Las Venturas** (`vegasE`, `vegasN`, `vegasS`, `vegasW` e streams binários)
  - **Bone County / Deserto** (`countn2` e streams binários)
  - **Tierra Robada** (`countryN` e streams binários)
  - **Bayside** (`sfn` e streams binários)
- **Pontes de acesso removidas (vãos sobre água e postes):**
  - **Gant Bridge** (ponte vermelha entre San Fierro e Bayside)
  - **Garver Bridge** (ponte rodoviária entre San Fierro e Tierra Robada)
  - **Kincaid Bridge** (ponte ferroviária vermelha entre San Fierro e Tierra Robada)
  - **Martin Bridge**, **Fallow Bridge**, **Mako Span** e **Frederick Bridge** (ligações entre Red County e o norte)
  - As cabeceiras em terra no lado de San Fierro e Red County são preservadas para evitar buracos nas ruas e na costa.
- **Leito elevado removido (`seabed.ipl`):**
  - Remove os 10 pares (modelo + LOD) de leito da Represa Sherman e da costa norte cujas malhas alcançam ou ultrapassam `Z = 0`, evitando ilhotas ou morros surgindo no meio do oceano.
- **Proteção total ao continente sul:**
  - **3.871 modelos exclusivos** do norte removidos em 106 faixas contíguas.
  - **229 modelos compartilhados** com o resto do mapa (árvores, postes, cercas, placas, etc.) removidos por **268 esferas seguras**, com folga mínima verificada de **5,17 m** em relação a qualquer objeto de Los Santos, Red County ou San Fierro.
  - Total de **4.139 chamadas `removeWorldModel`** executadas apenas no `interior = 0` (os interiores em `interior ~= 0` não são afetados).

### 2. Substituição completa por água sem falhas
- **Remoção de água elevada (27 polígonos):** afunda via `setWaterLevel(..., -5000)` os 18 polígonos do reservatório da **Represa Sherman** (`Z = 40.6`) e as **9 piscinas** de Las Venturas (`Z = 7.56` a `16.40`), impedindo blocos de água flutuando no ar.
- **Oceano contínuo em `Z = 0` (74 quads `createWater`):** preenche exatamente os **9.923.408 m²** da área seca removida com coordenadas pares e **zero sobreposição** sobre os quads originais do `water.dat`, eliminando piscadas (Z-fighting) e buracos no mar.
- **Oclusões desativadas:** chama `setOcclusionsEnabled(false)` para impedir que objetos ou trechos próximos à borda de San Fierro e Red County sumam ao girar a câmera.

### 3. Reversão limpa e desempenho
- Executa **100% no cliente** (~21 KB no total), sem gerar tráfego de sincronização de `removeWorldModel` no servidor.
- Os quads de água são criados na **dimensão `0`**, mantendo compatibilidade com mapas customizados em outras dimensões (como o `lootbay`).
- Ao parar o resource (`stop removels`), o evento `onClientResourceStop` restaura exatamente os modelos removidos (`restoreWorldModel`, sem usar `restoreAllWorldModels`), destrói os quads de água criados, chama `resetWaterLevel()` e restaura o estado anterior das oclusões.

---

## Estrutura dos arquivos

| Arquivo | Função |
| --- | --- |
| `meta.xml` | Manifesto do resource (`type="script"`, MTA 1.6+, scripts client-side). |
| `data.lua` | Tabelas compactas com faixas de modelos exclusivos, esferas seguras, águas elevadas e quads do oceano. |
| `client.lua` | Aplica a remoção e a criação da água ao iniciar e reverte tudo ao parar o resource. |
| `README.md` | Esta documentação. |

---

## Instalação e uso

1. Mantenha a pasta `removels` dentro de `server/mods/deathmatch/resources/[removels]/removels`.
2. Para iniciar automaticamente com o servidor, adicione a linha abaixo no `mtaserver.conf`:
   ```xml
   <resource src="removels" startup="1" protected="0" />
   ```
3. No console do servidor MTA, execute:
   ```text
   refresh
   start removels
   ```
4. Para desativar e restaurar a Ilha Norte original a qualquer momento:
   ```text
   stop removels
   ```

---

## Observações

- **Spawns do gamemode `play`:** o gamemode `play` padrão do MTA inclui dois pontos de spawn na área removida (Tierra Robada e Las Venturas). Se você utiliza o `play`, remova ou altere esses spawns para evitar que jogadores nasçam no mar.
- **Mapa 2D / Radar (F11):** a remoção altera o mundo 3D e a água; a textura estática do radar/mapa `F11` do GTA:SA continua mostrando o desenho original do norte a menos que você utilize um resource de radar customizado.
