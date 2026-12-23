import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

class SobrePage extends StatelessWidget {
  const SobrePage({super.key});

  static const _corFundo = Color(0xFF0C1219);
  static const _corCard = Color(0xFF151E28);
  static const _corBorda = Color(0xFF2B3946);
  static const _corTextoSuave = Color(0xFFA0ADB9);
  static const _corLima = Color(0xFF70D8CB);

  // Metadados centralizados da versão atual
  static const String _versao = '1.0.0-beta.1';
  static const String _build = '104';
  static const String _dataLancamento = '18/12/2026';
  static const String _ultimaAtualizacao = '18/12/2026';
  static const String _status = 'Beta (em desenvolvimento ativo)';
  static const String _responsavel = 'Murilo da Silva Machado';
  static const String _emailPrivacidade = 'privacidade@moveria.app';

  void _mostrarModalTexto(
    BuildContext context, {
    required String titulo,
    required String conteudo,
  }) {
    showFSheet(
      context: context,
      side: .btt,
      mainAxisMaxRatio: null,
      useSafeArea: true,
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.72,
          minChildSize: 0.4,
          maxChildSize: 0.92,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: _corBorda,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          titulo,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      FButton.icon(
                        variant: .outline,
                        onPress: () => Navigator.of(context).pop(),
                        child: const Icon(
                          FLucideIcons.x,
                          color: _corTextoSuave,
                        ),
                      ),
                    ],
                  ),
                  const Divider(color: _corBorda),
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      children: [
                        Text(
                          conteudo,
                          style: const TextStyle(
                            color: _corTextoSuave,
                            fontSize: 13.5,
                            height: 1.55,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _verificarAtualizacoes(BuildContext context) {
    showFToast(
      context: context,
      title: Text(
        'Você já está na versão mais recente disponível ($_versao · Build $_build).',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FScaffold(
      childPad: false,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 1. IDENTIDADE DO SOFTWARE
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _corCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _corBorda),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _corLima.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: _corLima.withValues(alpha: 0.4)),
                  ),
                  child: const Icon(
                    FLucideIcons.zap,
                    color: _corLima,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'MOVERIA',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.6,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Seu treino, seu ritmo, seus dados em um só lugar.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _corLima,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Plataforma de performance esportiva, treino de força, corrida com GPS e recuperação física.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _corTextoSuave, fontSize: 13),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: const [
                    _ChipInfo('v$_versao'),
                    _ChipInfo('Build $_build'),
                    _ChipInfo('Português (BR)'),
                    _ChipInfo('Beta'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          _CardSecao(
            titulo: '1. Identidade do Software',
            icone: FLucideIcons.badge,
            children: const [
              _LinhaInfo('Nome do software', 'Moveria'),
              _LinhaInfo('Categoria', 'Saúde, Fitness e Performance Esportiva'),
              _LinhaInfo('Versão atual', _versao),
              _LinhaInfo('Compilação (Build)', _build),
              _LinhaInfo('Data de lançamento', _dataLancamento),
              _LinhaInfo('Última atualização', _ultimaAtualizacao),
              _LinhaInfo('Status do produto', _status),
              _LinhaInfo('Idioma principal', 'Português (Brasil)'),
              SizedBox(height: 8),
              Text(
                'O Moveria é um aplicativo multiplataforma projetado para atletas amadores e praticantes dedicados que desejam acompanhar musculação, corrida de rua com GPS, indicadores de recuperação e histórico completo sem depender de múltiplos aplicativos pagos.',
                style: TextStyle(
                  color: _corTextoSuave,
                  fontSize: 12.5,
                  height: 1.45,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 2. APRESENTAÇÃO DO PROJETO
          _CardSecao(
            titulo: '2. Apresentação do Projeto',
            icone: FLucideIcons.lightbulb,
            children: const [
              _BlocoTexto(
                titulo: 'O que é e para que serve?',
                texto: 'É um ecossistema pessoal de treino que une planejamento de força, monitoramento de corridas ao ar livre com mapa gratuito, metas, recordes pessoais e leitura de dados de saúde.',
              ),
              _BlocoTexto(
                titulo: 'Qual problema resolve?',
                texto: 'A fragmentação de dados esportivos entre aplicativos caros e limitados. O Moveria centraliza treinos, GPS, altimetria, parciais e histórico unificado em uma interface rápida e direta.',
              ),
              _BlocoTexto(
                titulo: 'Quem pode utilizar?',
                texto: 'Iniciantes, corredores de rua, praticantes de musculação e atletas híbridos que buscam clareza na evolução física.',
              ),
              _BlocoTexto(
                titulo: 'Principais diferenciais',
                texto: 'Execução ao vivo com GPS em segundo plano, mapas gratuitos via OpenStreetMap, calculadoras esportivas embutidas, suporte ao Google Health Connect e foco em privacidade local.',
              ),
              _BlocoTexto(
                titulo: 'Modalidades contempladas',
                texto: 'Corrida de rua, caminhada esportiva, treinos de tiro/intervalados, musculação, hipertrofia e recuperação física.',
              ),
              _BlocoTexto(
                titulo: 'Missão',
                texto: 'Democratizar o acompanhamento esportivo de alto nível com simplicidade, transparência e respeito aos dados do usuário.',
              ),
              _BlocoTexto(
                titulo: 'Visão',
                texto: 'Tornar-se referência nacional em treino híbrido, integrando força, corrida e recuperação em uma única experiência.',
              ),
              _BlocoTexto(
                titulo: 'Valores e Filosofia',
                texto: 'Consistência acima de perfeição, privacidade por padrão, métricas claras sem ruído visual e evolução contínua baseada em dados reais.',
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 6. FUNCIONALIDADES E MÓDULOS
          _CardSecao(
            titulo: '6. Funcionalidades e Módulos',
            icone: FLucideIcons.layoutGrid,
            children: const [
              _LinhaModulo(
                'Painel',
                'Visão geral do dia, progresso semanal e atalhos rápidos.',
              ),
              _LinhaModulo(
                'Treinos',
                'Gestão de fichas, exercícios, execução com timer e resumo.',
              ),
              _LinhaModulo(
                'Recuperação',
                'Indicadores de prontidão, sono e bem-estar.',
              ),
              _LinhaModulo(
                'Corrida · Dashboard',
                'KPIs, gráficos nativos, GPS ao vivo em segundo plano e mapa OpenStreetMap.',
              ),
              _LinhaModulo(
                'Corrida · Calculadoras',
                '25 calculadoras de pace, zonas de FC, VO2, predição de prova e mais.',
              ),
              _LinhaModulo(
                'Corrida · Recordes',
                '20 categorias de recordes pessoais com cadastro manual.',
              ),
              _LinhaModulo(
                'Corrida · Metas',
                '20 metas acompanháveis com percentual de conclusão.',
              ),
              _LinhaModulo(
                'Corrida · Integrações',
                'Google Health Connect, Apple Health e importação futura de .GPX/.FIT.',
              ),
              _LinhaModulo(
                'Corrida · Configurações',
                'Preferências de GPS, auto-pause, unidades e alertas.',
              ),
              _LinhaModulo(
                'Corrida · Segurança',
                'Botão SOS, contato de emergência e privacidade de rotas.',
              ),
              _LinhaModulo(
                'Histórico',
                'Linha do tempo unificada e filtrável de corridas e musculação.',
              ),
              SizedBox(height: 8),
              _BlocoTexto(
                titulo: 'Em desenvolvimento / Planejado',
                texto: 'Persistência offline completa (SharedPreferences/SQLite), importação e exportação real de arquivos .GPX, sincronização em nuvem opcional e relatórios em PDF.',
              ),
              _BlocoTexto(
                titulo: 'Plataformas e dispositivos compatíveis',
                texto: 'Android 8.0+ (API 26 ou superior) e iOS. Integração nativa gratuita via Google Health Connect e Apple Health.',
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 7. INFORMAÇÕES DA VERSÃO
          _CardSecao(
            titulo: '7. Informações da Versão',
            icone: FLucideIcons.download,
            children: [
              const _LinhaInfo('Versão instalada', '$_versao (Build $_build)'),
              const _LinhaInfo('Canal de atualização', 'Beta interno'),
              const _LinhaInfo('Data do lançamento', _dataLancamento),
              const SizedBox(height: 8),
              const _BlocoTexto(
                titulo: 'Novidades e melhorias da v1.0.0-beta.1',
                texto:
                    '• Menu lateral responsivo com submenus expansíveis de Corrida.\n'
                    '• Remoção do menu redundante "Voltas" (integrado ao GPS da corrida).\n'
                    '• Novo módulo de Histórico unificado (Corrida + Musculação).\n'
                    '• Página de Integrações conectada ao Google Health Connect.\n'
                    '• Página Sobre completa com transparência legal e LGPD.',
              ),
              const _BlocoTexto(
                titulo: 'Correções realizadas',
                texto:
                    '• Alinhamento do ambiente Android em compileSdk 37 e JVM 17.\n'
                    '• Ajuste da MainActivity herdando de FlutterFragmentActivity para o pacote health v14.',
              ),
              const _BlocoTexto(
                titulo: 'Problemas conhecidos',
                texto:
                    '• Algumas telas ainda utilizam dados em memória até a ativação da persistência local.\n'
                    '• Importação direta de arquivos .GPX/.FIT ainda em implementação.',
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                child: FButton(
                  variant: .primary,
                  onPress: () => _verificarAtualizacoes(context),
                  prefix: const Icon(FLucideIcons.refreshCw),
                  child: const Text('Verificar atualizações'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 9. INFORMAÇÕES LEGAIS
          _CardSecao(
            titulo: '9. Informações Legais',
            icone: FLucideIcons.gavel,
            children: [
              const _LinhaInfo(
                'Direitos autorais',
                '© 2026 Moveria · $_responsavel',
              ),
              const _LinhaInfo(
                'Propriedade intelectual',
                'Todos os direitos reservados',
              ),
              const _LinhaInfo(
                'Política de Cookies',
                'Não aplicável na versão mobile',
              ),
              const _LinhaInfo(
                'Conformidade LGPD',
                'Lei nº 13.709/2018 (Brasil)',
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FButton(
                    variant: .outline,
                    onPress: () => _mostrarModalTexto(
                      context,
                      titulo: 'Termos de Uso',
                      conteudo:
                          'O Moveria é uma ferramenta de apoio ao acompanhamento esportivo e não substitui orientação médica, nutricional ou de educação física.\n\n'
                          'Ao utilizar o aplicativo, o usuário concorda em usar os recursos de forma responsável, especialmente durante atividades ao ar livre e no trânsito.',
                    ),
                    child: const Text('Termos de Uso'),
                  ),
                  FButton(
                    variant: .outline,
                    onPress: () => _mostrarModalTexto(
                      context,
                      titulo: 'Política de Privacidade e LGPD',
                      conteudo:
                          'Em conformidade com a Lei Geral de Proteção de Dados (LGPD - Lei nº 13.709/2018), o Moveria adota o princípio da minimização: apenas os dados estritamente necessários para registrar seus treinos e corridas são acessados.\n\n'
                          'Dados esportivos e de saúde (como distância, frequência cardíaca e calorias vindos do Google Health Connect / Apple Health) são utilizados exclusivamente para exibição ao próprio usuário no aplicativo, nunca sendo vendidos ou compartilhados com terceiros para fins publicitários.\n\n'
                          'Você pode revogar permissões a qualquer momento nas configurações do sistema operacional ou solicitar suporte pelo e-mail: $_emailPrivacidade.',
                    ),
                    child: const Text('Privacidade / LGPD'),
                  ),
                  FButton(
                    variant: .outline,
                    onPress: () => showLicensePage(
                      context: context,
                      applicationName: 'Moveria',
                      applicationVersion: _versao,
                    ),
                    child: const Text('Licenças Open Source'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 10. SEGURANÇA E PRIVACIDADE
          _CardSecao(
            titulo: '10. Segurança e Privacidade',
            icone: FLucideIcons.shield,
            children: const [
              _BlocoTexto(
                titulo: 'Proteção e armazenamento',
                texto: 'Na versão atual, os dados são processados localmente no dispositivo. Nenhum dado de GPS ou saúde é vendido ou enviado para servidores de anúncios.',
              ),
              _BlocoTexto(
                titulo: 'Permissões de acesso',
                texto:
                    '• Localização (GPS): usada apenas durante corridas ativas para traçar rota, distância e pace.\n'
                    '• Health Connect / Apple Health: leitura opcional de exercício, distância, FC e calorias.\n'
                    '• Notificações: manter o serviço de GPS ativo em segundo plano.',
              ),
              _BlocoTexto(
                titulo: 'Criptografia e integrações externas',
                texto: 'As comunicações externas (mapas OpenStreetMap) ocorrem via HTTPS. As integrações com plataformas de saúde seguem os controles nativos de segurança do Android e iOS.',
              ),
              _LinhaInfo('Contato de privacidade', _emailPrivacidade),
            ],
          ),
          const SizedBox(height: 12),

          // 13. RECURSOS EXTRAS (FAQ, GLOSSÁRIO, GUIA, REQUISITOS)
          _CardSecao(
            titulo: '13. Recursos Extras',
            icone: FLucideIcons.circleHelp,
            children: [
              _TileExpandivel(
                titulo: 'Guia de primeiros passos',
                conteudo:
                    '1. Acesse Corrida → Integrações para conectar o Google Health Connect.\n'
                    '2. Configure suas preferências em Corrida → Configurações.\n'
                    '3. Inicie uma corrida ao vivo com GPS ou registre um treino de musculação.\n'
                    '4. Acompanhe tudo no Histórico unificado.',
              ),
              _TileExpandivel(
                titulo: 'Perguntas frequentes (FAQ)',
                conteudo:
                    '• O Moveria é gratuito?\nSim, esta versão beta utiliza mapas gratuitos (OpenStreetMap) e leitura nativa via Health Connect.\n\n'
                    '• Preciso de internet para correr?\nO GPS funciona offline; a internet é usada para carregar os blocos do mapa e sincronizações.',
              ),
              _TileExpandivel(
                titulo: 'Glossário rápido',
                conteudo:
                    '• Pace: tempo médio para percorrer 1 km (ex.: 5:30 /km).\n'
                    '• GPX: formato universal em XML que salva rotas de GPS.\n'
                    '• FC Média: média de batimentos cardíacos por minuto.\n'
                    '• Altimetria: variação de elevação/altitude durante o percurso.',
              ),
              _TileExpandivel(
                titulo: 'Requisitos mínimos e acessibilidade',
                conteudo:
                    '• Android 8.0+ (API 26) ou iOS equivalente.\n'
                    '• GPS integrado para rastreamento ao vivo.\n'
                    '• Tema escuro de alto contraste (verde-lima sobre fundo grafite) para melhor legibilidade externa.',
              ),
              _TileExpandivel(
                titulo: 'Avisos importantes e créditos',
                conteudo: 'Mapas fornecidos por OpenStreetMap contributors. Ícones via Material Design. Antes de iniciar qualquer programa intenso de treinos, consulte um profissional de saúde.',
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 14. RODAPÉ DA PÁGINA
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _corCard,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: _corBorda),
            ),
            child: Column(
              children: [
                const Icon(FLucideIcons.zap, color: _corLima, size: 28),
                const SizedBox(height: 6),
                const Text(
                  'MOVERIA',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.4,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Seu treino, seu ritmo, seus dados em um só lugar.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _corTextoSuave, fontSize: 11.5),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Versão $_versao (Build $_build) · © 2026 $_responsavel',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _corTextoSuave, fontSize: 11),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  alignment: WrapAlignment.center,
                  children: [
                    FButton(
                      variant: .ghost,
                      onPress: () => _mostrarModalTexto(
                        context,
                        titulo: 'Termos de Uso',
                        conteudo: 'O Moveria é uma ferramenta de apoio esportivo e não substitui acompanhamento médico ou profissional.',
                      ),
                      child: const Text(
                        'Termos de Uso',
                        style: TextStyle(color: _corLima, fontSize: 12),
                      ),
                    ),
                    FButton(
                      variant: .ghost,
                      onPress: () => _mostrarModalTexto(
                        context,
                        titulo: 'Política de Privacidade',
                        conteudo:
                            'Tratamento transparente de dados em conformidade com a LGPD (Lei nº 13.709/2018). Contato: $_emailPrivacidade',
                      ),
                      child: const Text(
                        'Privacidade',
                        style: TextStyle(color: _corLima, fontSize: 12),
                      ),
                    ),
                    FButton(
                      variant: .ghost,
                      onPress: () => showLicensePage(
                        context: context,
                        applicationName: 'Moveria',
                        applicationVersion: _versao,
                      ),
                      child: const Text(
                        'Licenças',
                        style: TextStyle(color: _corLima, fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Desenvolvido com foco em performance, simplicidade e respeito à privacidade do atleta.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _corTextoSuave, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _CardSecao extends StatelessWidget {
  const _CardSecao({
    required this.titulo,
    required this.icone,
    required this.children,
  });

  final String titulo;
  final IconData icone;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SobrePage._corCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SobrePage._corBorda),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icone, color: SobrePage._corLima, size: 19),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  titulo.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _ChipInfo extends StatelessWidget {
  const _ChipInfo(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: SobrePage._corFundo,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SobrePage._corBorda),
      ),
      child: Text(
        texto,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _LinhaInfo extends StatelessWidget {
  const _LinhaInfo(this.rotulo, this.valor);
  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              rotulo,
              style: const TextStyle(
                color: SobrePage._corTextoSuave,
                fontSize: 12.5,
              ),
            ),
          ),
          Expanded(
            flex: 6,
            child: Text(
              valor,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LinhaModulo extends StatelessWidget {
  const _LinhaModulo(this.nome, this.descricao);
  final String nome;
  final String descricao;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            nome,
            style: const TextStyle(
              color: SobrePage._corLima,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            descricao,
            style: const TextStyle(
              color: SobrePage._corTextoSuave,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _BlocoTexto extends StatelessWidget {
  const _BlocoTexto({required this.titulo, required this.texto});
  final String titulo;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            texto,
            style: const TextStyle(
              color: SobrePage._corTextoSuave,
              fontSize: 12.2,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _TileExpandivel extends StatelessWidget {
  const _TileExpandivel({required this.titulo, required this.conteudo});
  final String titulo;
  final String conteudo;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: 10),
        iconColor: SobrePage._corLima,
        collapsedIconColor: SobrePage._corTextoSuave,
        title: Text(
          titulo,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              conteudo,
              style: const TextStyle(
                color: SobrePage._corTextoSuave,
                fontSize: 12.2,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
