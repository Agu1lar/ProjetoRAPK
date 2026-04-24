import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:signature/signature.dart';
import 'package:rapk/services/pdf_upload_service.dart';
import 'package:rapk/services/server_file_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('pt_BR');
  await PdfUploadService.loadSavedServerUrl();
  // Limpar documentos antigos (mais de 30 dias)
  await ReportStore.cleanupOldCertificates();
  await ReportStore.cleanupOldReports();
  runApp(const ReportApp());
}

/// Cores da marca (logo: preto, branco, vermelho).
abstract final class AppBrand {
  static const Color red = Color(0xFFB71C1C);
  static const Color redDark = Color(0xFF8B0000);
  static const Color black = Color(0xFF0A0A0A);
  static const Color blackSoft = Color(0xFF1C1C1C);
  static const Color white = Color(0xFFFFFFFF);
  static const Color scaffold = Color(0xFFF5F5F5);
  static const Color surfaceMuted = Color(0xFFEEEEEE);
}

class ReportApp extends StatelessWidget {
  const ReportApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Relatórios RAPK',
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => ScrollConfiguration(
        behavior: const MaterialScrollBehavior().copyWith(
          overscroll: false,
          scrollbars: false,
        ),
        child: child ?? const SizedBox.shrink(),
      ),
      theme: ThemeData(
        colorScheme: ColorScheme.light(
          primary: AppBrand.red,
          onPrimary: AppBrand.white,
          secondary: AppBrand.blackSoft,
          onSecondary: AppBrand.white,
          surface: AppBrand.white,
          onSurface: AppBrand.black,
        ),
        scaffoldBackgroundColor: AppBrand.scaffold,
        useMaterial3: true,
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          },
        ),
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppBrand.blackSoft,
          contentTextStyle: const TextStyle(color: AppBrand.white),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          foregroundColor: AppBrand.black,
          surfaceTintColor: Colors.transparent,
        ),
        cardTheme: CardThemeData(
          color: AppBrand.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppBrand.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 18,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppBrand.red, width: 2),
          ),
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppBrand.white, AppBrand.scaffold],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            physics: const BouncingScrollPhysics(),
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(32),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppBrand.black, AppBrand.blackSoft],
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 24,
                      offset: Offset(0, 18),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppBrand.red.withValues(alpha: 0.95),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        'Fluxo técnico e profissional',
                        style: TextStyle(
                          color: AppBrand.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Gerador de\nDocumentos RAPK',
                      style: textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppBrand.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Crie relatórios, certificados e carteirinhas profissionais com assinatura digital.',
                      style: textTheme.bodyLarge?.copyWith(
                        color: AppBrand.white.withValues(alpha: 0.88),
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Acesso rápido',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppBrand.black,
                ),
              ),
              const SizedBox(height: 14),
              HomeCard(
                title: 'Gerar Relatório Técnico',
                subtitle: 'Formulário completo com assinatura e PDF.',
                icon: Icons.description_outlined,
                color: AppBrand.red,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ReportFormPage(),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              HomeCard(
                title: 'Gerar Certificado / Carteirinha',
                subtitle: 'Emissão de documentos de treinamento.',
                icon: Icons.card_membership_rounded,
                color: AppBrand.redDark,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const DocumentFormPage(),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              HomeCard(
                title: 'Configurações de Assinatura',
                subtitle: 'Salve a assinatura do instrutor de treinamento.',
                icon: Icons.settings_rounded,
                color: AppBrand.blackSoft,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const SettingsPage()),
                ),
              ),
              const SizedBox(height: 16),
              HomeCard(
                title: 'Histórico',
                subtitle: 'Consulte os documentos salvos no dispositivo.',
                icon: Icons.storage_rounded,
                color: AppBrand.red,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const HistoryPage()),
                ),
              ),
              const SizedBox(height: 16),
              HomeCard(
                title: 'Arquivos no Servidor',
                subtitle:
                    'Verifique os PDFs em tempo real pelo ngrok/servidor.',
                icon: Icons.cloud_done_rounded,
                color: AppBrand.blackSoft,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ServerFilesPage(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Histórico'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Relatórios'),
              Tab(text: 'Certificados'),
            ],
          ),
        ),
        body: const TabBarView(children: [ReportsList(), CertificatesList()]),
      ),
    );
  }
}

class ServerFilesPage extends StatefulWidget {
  const ServerFilesPage({super.key});

  @override
  State<ServerFilesPage> createState() => _ServerFilesPageState();
}

class _ServerFilesPageState extends State<ServerFilesPage> {
  late Future<ServerFilesResult> _future;
  final TextEditingController _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _future = ServerFileService.listFiles();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    setState(() {
      _future = ServerFileService.listFiles(query: _search.text);
    });
  }

  Future<void> _openFile(ServerFileItem item) async {
    try {
      final bytes = await ServerFileService.downloadFile(item.name);
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PdfPage(
            pdfBytes: bytes,
            path: item.publicUrl.isEmpty ? item.name : item.publicUrl,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Nao foi possivel abrir o arquivo: $e')),
      );
    }
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Arquivos no Servidor')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _search,
                    decoration: const InputDecoration(
                      hintText: 'Buscar por empresa, colaborador ou arquivo',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                    onSubmitted: (_) => _reload(),
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: _reload,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Atualizar'),
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<ServerFilesResult>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }

                final result = snapshot.data;
                if (result == null || !result.success) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        result?.message ??
                            'Nao foi possivel consultar o servidor.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                if (result.files.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: _reload,
                    child: ListView(
                      children: const [
                        SizedBox(height: 220),
                        Center(
                          child: Text('Nenhum arquivo encontrado no servidor.'),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _reload,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: result.files.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = result.files[index];
                      return Card(
                        child: ListTile(
                          leading: const Icon(
                            Icons.picture_as_pdf_rounded,
                            color: AppBrand.red,
                          ),
                          title: Text(
                            item.colaborador.isEmpty
                                ? item.name.split('/').last
                                : item.colaborador,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            '${item.empresa} | ${_formatBytes(item.size)} | '
                            '${DateFormat('dd/MM/yyyy HH:mm').format(item.modified.toLocal())}\n'
                            '${item.name}',
                          ),
                          isThreeLine: true,
                          trailing: IconButton(
                            icon: const Icon(Icons.open_in_new_rounded),
                            onPressed: () => _openFile(item),
                          ),
                          onTap: () => _openFile(item),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class DocumentFormPage extends StatefulWidget {
  const DocumentFormPage({super.key, this.record});

  final CertificateRecord? record;

  @override
  State<DocumentFormPage> createState() => _DocumentFormPageState();
}

class _DocumentFormPageState extends State<DocumentFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nome;
  late final TextEditingController _cpf;
  late final TextEditingController _data;
  late final TextEditingController _treinamento;
  late final TextEditingController _empresa;
  late final TextEditingController _endereco;
  late final TextEditingController _cargaHoraria;
  late final TextEditingController _alturaMaquina;
  late final TextEditingController _funcaoColaborador;
  late final TextEditingController _tipoGrupo;
  late final TextEditingController _nomeInstrutor;
  late final TextEditingController _cargoInstrutor;
  late final TextEditingController _nomeCoordenador;
  late final TextEditingController _cargoCoordenador;

  Uint8List? _assinaturaParticipante;
  Uint8List? _assinaturaCoordenador;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final rec = widget.record;
    _nome = TextEditingController(text: rec?.nome);
    _cpf = TextEditingController(text: rec?.cpf);
    _data = TextEditingController(
      text: rec?.data ?? DateFormat('dd/MM/yyyy').format(DateTime.now()),
    );
    _treinamento = TextEditingController(text: rec?.treinamento);
    _empresa = TextEditingController(text: rec?.empresa);
    _endereco = TextEditingController(text: rec?.endereco);
    _cargaHoraria = TextEditingController(
      text: rec?.cargaHoraria ?? '08 HORAS',
    );
    _alturaMaquina = TextEditingController(text: rec?.alturaMaquina ?? '');
    _funcaoColaborador = TextEditingController(
      text: rec?.funcaoColaborador ?? '',
    );
    _tipoGrupo = TextEditingController(text: rec?.tipoGrupo ?? '');
    if (rec != null) {
      _nomeInstrutor = TextEditingController(text: rec.nomeInstrutor);
      _cargoInstrutor = TextEditingController(text: rec.cargoInstrutor);
      _nomeCoordenador = TextEditingController(text: rec.nomeCoordenador);
      _cargoCoordenador = TextEditingController(text: rec.cargoCoordenador);
      if (rec.assinaturaParticipanteBase64.isNotEmpty) {
        try {
          _assinaturaParticipante = base64Decode(
            rec.assinaturaParticipanteBase64,
          );
        } catch (_) {}
      }
      if (rec.assinaturaCoordenadorBase64.isNotEmpty) {
        try {
          _assinaturaCoordenador = base64Decode(
            rec.assinaturaCoordenadorBase64,
          );
        } catch (_) {}
      }
    } else {
      _nomeInstrutor = TextEditingController();
      _cargoInstrutor = TextEditingController();
      _nomeCoordenador = TextEditingController();
      _cargoCoordenador = TextEditingController();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadDefaultsForNewCertificate();
      });
    }
  }

  Future<void> _loadDefaultsForNewCertificate() async {
    final d = await ReportStore.loadCertificateFieldDefaults();
    if (!mounted || widget.record != null) return;
    setState(() {
      _nomeInstrutor.text = d.nomeInstrutor;
      _cargoInstrutor.text = d.cargoInstrutor;
      _nomeCoordenador.text = d.nomeCoordenador;
      _cargoCoordenador.text = d.cargoCoordenador;
    });
  }

  @override
  void dispose() {
    _nome.dispose();
    _cpf.dispose();
    _data.dispose();
    _treinamento.dispose();
    _empresa.dispose();
    _endereco.dispose();
    _cargaHoraria.dispose();
    _alturaMaquina.dispose();
    _funcaoColaborador.dispose();
    _tipoGrupo.dispose();
    _nomeInstrutor.dispose();
    _cargoInstrutor.dispose();
    _nomeCoordenador.dispose();
    _cargoCoordenador.dispose();
    super.dispose();
  }

  Future<void> _abrirAssinaturaParticipante() async {
    final bytes = await Navigator.of(context).push<Uint8List?>(
      MaterialPageRoute<Uint8List?>(builder: (_) => const SignaturePage()),
    );
    if (bytes != null) setState(() => _assinaturaParticipante = bytes);
  }

  Future<void> _abrirAssinaturaCoordenador() async {
    final bytes = await Navigator.of(context).push<Uint8List?>(
      MaterialPageRoute<Uint8List?>(builder: (_) => const SignaturePage()),
    );
    if (bytes != null) setState(() => _assinaturaCoordenador = bytes);
  }

  void _removerAssinaturaParticipante() {
    setState(() => _assinaturaParticipante = null);
  }

  void _removerAssinaturaCoordenador() {
    setState(() => _assinaturaCoordenador = null);
  }

  void _iniciarNovoCadastro() {
    setState(() {
      _nome.clear();
      _cpf.clear();
      _assinaturaParticipante = null;
    });

    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Novo cadastro iniciado. Os dados do aluno foram limpos e o restante foi mantido.',
        ),
      ),
    );
  }

  Future<void> _gerarDocumentos() async {
    if (!_formKey.currentState!.validate()) return;
    // Assinaturas são opcionais

    // Validar correspondência de campos
    if (!_validarCorrespondenciaCarteirinha()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Verifique se todos os campos obrigatórios foram preenchidos corretamente.',
          ),
        ),
      );
      return;
    }

    final instrSig = await ReportStore.loadSignature('instrutor');
    final coordSig = await ReportStore.loadSignature('coordenador');
    if (!mounted) return;

    setState(() => _saving = true);
    try {
      final generatedAt = DateTime.now();
      final participanteB64 = _assinaturaParticipante != null
          ? base64Encode(_assinaturaParticipante!)
          : '';
      final coordB64 = _assinaturaCoordenador != null
          ? base64Encode(_assinaturaCoordenador!)
          : '';
      final record = CertificateRecord(
        id: widget.record?.id ?? generatedAt.millisecondsSinceEpoch.toString(),
        nome: _nome.text.trim(),
        cpf: _cpf.text.trim(),
        data: _data.text.trim(),
        treinamento: _treinamento.text.trim(),
        empresa: _empresa.text.trim(),
        endereco: _endereco.text.trim(),
        cargaHoraria: _cargaHoraria.text.trim().isEmpty
            ? '08 HORAS'
            : _cargaHoraria.text.trim(),
        alturaMaquina: _alturaMaquina.text.trim(),
        funcaoColaborador: _funcaoColaborador.text.trim(),
        tipoGrupo: _tipoGrupo.text.trim(),
        nomeInstrutor: _nomeInstrutor.text.trim().isEmpty
            ? 'Instrutor'
            : _nomeInstrutor.text.trim(),
        cargoInstrutor: _cargoInstrutor.text.trim().isEmpty
            ? 'Instrutor de Treinamento'
            : _cargoInstrutor.text.trim(),
        nomeCoordenador: _nomeCoordenador.text.trim().isEmpty
            ? 'Flaviano Queiroz'
            : _nomeCoordenador.text.trim(),
        cargoCoordenador: _cargoCoordenador.text.trim().isEmpty
            ? 'Coordenador de Manutenção'
            : _cargoCoordenador.text.trim(),
        assinaturaParticipanteBase64: participanteB64,
        assinaturaCoordenadorBase64: coordB64,
        criadoEm: widget.record?.criadoEm ?? generatedAt,
      );

      await ReportStore.saveCertificate(record);
      await ReportStore.saveCertificateFieldDefaults(
        CertificateFieldDefaults(
          nomeInstrutor: record.nomeInstrutor,
          cargoInstrutor: record.cargoInstrutor,
          nomeCoordenador: record.nomeCoordenador,
          cargoCoordenador: record.cargoCoordenador,
        ),
      );

      final pdfBytes = await PdfService.buildCertificateAndCard(
        record: record,
        instrSig: instrSig ?? Uint8List(0),
        coordSig: coordSig ?? Uint8List(0),
      );
      final cardPdfBytes = await PdfService.buildCardOnlyPdf(record: record);
      await PdfService.buildAndSaveCardDocx(record: record);

      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PdfPage(
            pdfBytes: pdfBytes,
            path: 'Documentos_${record.nome}',
            certificateRecord: record,
            extraPdfAttachments: [
              PdfAttachment(
                filename: 'carteirinha_${record.nome}.pdf',
                bytes: cardPdfBytes,
              ),
            ],
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Valida correspondência entre campos do formulário e documentos que serão gerados
  bool _validarCorrespondenciaCarteirinha() {
    // Verificar campos obrigatórios que aparecem na carteirinha
    if (_nome.text.trim().isEmpty) return false;
    if (_cpf.text.trim().isEmpty) return false;
    if (_empresa.text.trim().isEmpty) return false;
    if (_treinamento.text.trim().isEmpty) return false;
    if (_cargaHoraria.text.trim().isEmpty) return false;
    if (_alturaMaquina.text.trim().isEmpty) return false;
    if (_funcaoColaborador.text.trim().isEmpty) return false;
    if (_tipoGrupo.text.trim().isEmpty) return false;
    if (_nomeInstrutor.text.trim().isEmpty) return false;
    if (_data.text.trim().isEmpty) return false;
    // Campos do certificado
    if (_endereco.text.trim().isEmpty) return false;
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.record == null
              ? 'Certificado / carteirinha'
              : 'Editar certificado',
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppBrand.white, AppBrand.scaffold],
          ),
        ),
        child: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppBrand.black, AppBrand.blackSoft],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.record == null
                            ? 'Gerar documentos'
                            : 'Editar documentos',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppBrand.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Cores da marca: preto, branco e vermelho. Nome do instrutor e do coordenador são lembrados para o próximo certificado.',
                        style: TextStyle(
                          color: AppBrand.white.withValues(alpha: 0.88),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SectionCard(
                  title: 'Dados do Aluno',
                  titleColor: AppBrand.red,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _nome,
                        decoration: const InputDecoration(
                          labelText: 'Nome Completo',
                        ),
                        validator: requiredField,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _cpf,
                        decoration: const InputDecoration(labelText: 'CPF'),
                        validator: requiredField,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SectionCard(
                  title: 'Dados da Empresa',
                  titleColor: AppBrand.red,
                  child: TextFormField(
                    controller: _empresa,
                    decoration: const InputDecoration(labelText: 'Empresa'),
                    validator: requiredField,
                  ),
                ),
                const SizedBox(height: 16),
                SectionCard(
                  title: 'Instrutor / Responsável pelo treinamento',
                  titleColor: AppBrand.red,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _nomeInstrutor,
                        decoration: const InputDecoration(
                          labelText: 'Nome de quem ministra o treinamento',
                          hintText: 'Ex.: Ederson Diniz',
                        ),
                        validator: requiredField,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _cargoInstrutor,
                        decoration: const InputDecoration(
                          labelText: 'Cargo (opcional)',
                          hintText: 'Ex.: Instrutor de Treinamento',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SectionCard(
                  title: 'Coordenador de manutenção',
                  titleColor: AppBrand.red,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _nomeCoordenador,
                        decoration: const InputDecoration(
                          labelText: 'Nome do coordenador',
                          hintText: 'Flaviano Queiroz',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _cargoCoordenador,
                        decoration: const InputDecoration(
                          labelText: 'Cargo (opcional)',
                          hintText: 'Coordenador de Manutenção',
                        ),
                      ),
                      const SizedBox(height: 16),
                      _CertSignatureCaptureTile(
                        label:
                            'Assinatura do coordenador (fica só neste documento)',
                        accent: AppBrand.red,
                        tonal: AppBrand.surfaceMuted,
                        bytes: _assinaturaCoordenador,
                        onTap: _abrirAssinaturaCoordenador,
                        onClear: _removerAssinaturaCoordenador,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SectionCard(
                  title: 'Dados do Treinamento',
                  titleColor: AppBrand.red,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _treinamento,
                        decoration: const InputDecoration(
                          labelText: 'Treinamento',
                        ),
                        validator: requiredField,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _funcaoColaborador,
                        decoration: const InputDecoration(
                          labelText: 'Função do colaborador',
                        ),
                        validator: requiredField,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _tipoGrupo,
                        decoration: const InputDecoration(
                          labelText: 'Tipo / Grupo',
                        ),
                        validator: requiredField,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _data,
                        decoration: const InputDecoration(labelText: 'Data'),
                        validator: requiredField,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _endereco,
                        decoration: const InputDecoration(
                          labelText: 'Endereço do treinamento',
                        ),
                        validator: requiredField,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _cargaHoraria,
                        decoration: const InputDecoration(
                          labelText: 'Carga Horária',
                        ),
                        validator: requiredField,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _alturaMaquina,
                        decoration: const InputDecoration(
                          labelText: 'Altura da máquina',
                        ),
                        validator: requiredField,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SectionCard(
                  title: 'Assinatura do participante (cliente)',
                  titleColor: AppBrand.red,
                  child: _CertSignatureCaptureTile(
                    label:
                        'Assinatura do participante (armazenada apenas neste certificado)',
                    accent: AppBrand.red,
                    tonal: AppBrand.surfaceMuted,
                    bytes: _assinaturaParticipante,
                    onTap: _abrirAssinaturaParticipante,
                    onClear: _removerAssinaturaParticipante,
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.tonalIcon(
                  onPressed: _saving ? null : _iniciarNovoCadastro,
                  icon: const Icon(Icons.person_add_alt_1_rounded),
                  label: const Text('Novo cadastro'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.all(18),
                    foregroundColor: AppBrand.red,
                    backgroundColor: AppBrand.surfaceMuted,
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _saving ? null : _gerarDocumentos,
                  icon: _saving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppBrand.white,
                          ),
                        )
                      : const Icon(Icons.picture_as_pdf),
                  label: const Text('Gerar certificado e carteirinha'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.all(18),
                    backgroundColor: AppBrand.red,
                    foregroundColor: AppBrand.white,
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  Uint8List? _instrSig;
  Uint8List? _coordSig;
  late final TextEditingController _serverUrlController;

  @override
  void initState() {
    super.initState();
    _serverUrlController = TextEditingController(
      text: PdfUploadService.currentServerUrl(),
    );
    _loadSignatures();
  }

  @override
  void dispose() {
    _serverUrlController.dispose();
    super.dispose();
  }

  Future<void> _loadSignatures() async {
    final i = await ReportStore.loadSignature('instrutor');
    final c = await ReportStore.loadSignature('coordenador');
    setState(() {
      _instrSig = i;
      _coordSig = c;
    });
  }

  Future<void> _captureSignature(String type) async {
    final sig = await Navigator.of(context).push<Uint8List?>(
      MaterialPageRoute(builder: (_) => const SignaturePage()),
    );
    if (sig != null) {
      await ReportStore.saveSignature(type, sig);
      _loadSignatures();
    }
  }

  Future<void> _deleteSignature(String type) async {
    await ReportStore.deleteSignature(type);
    await _loadSignatures();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Assinatura removida com sucesso.')),
    );
  }

  Future<void> _saveServerUrl() async {
    final value = _serverUrlController.text.trim();
    await PdfUploadService.saveServerUrl(value);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          value.isEmpty
              ? 'URL do servidor removida. O app voltou ao modo padrao.'
              : 'URL do servidor salva com sucesso.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configurações')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SectionCard(
            title: 'Servidor de PDFs',
            titleColor: AppBrand.blackSoft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _serverUrlController,
                  decoration: const InputDecoration(
                    labelText: 'URL do servidor',
                    hintText: 'https://seu-ngrok.ngrok-free.app',
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Exemplos: http://192.168.5.10:3000 ou https://seu-tunel.ngrok-free.app',
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _saveServerUrl,
                        child: const Text('Salvar URL'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          _serverUrlController.clear();
                          await _saveServerUrl();
                        },
                        child: const Text('Limpar'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: 'Assinatura do Instrutor',
            titleColor: AppBrand.red,
            child: Column(
              children: [
                if (_instrSig != null)
                  Image.memory(_instrSig!, height: 100)
                else
                  const Text('Nenhuma assinatura salva'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _captureSignature('instrutor'),
                        child: const Text('Capturar Assinatura'),
                      ),
                    ),
                    if (_instrSig != null) ...[
                      const SizedBox(width: 12),
                      OutlinedButton(
                        onPressed: () => _deleteSignature('instrutor'),
                        child: const Text('Apagar'),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: 'Assinatura do Coordenador',
            titleColor: AppBrand.redDark,
            child: Column(
              children: [
                if (_coordSig != null)
                  Image.memory(_coordSig!, height: 100)
                else
                  const Text('Nenhuma assinatura salva'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _captureSignature('coordenador'),
                        child: const Text('Capturar Assinatura'),
                      ),
                    ),
                    if (_coordSig != null) ...[
                      const SizedBox(width: 12),
                      OutlinedButton(
                        onPressed: () => _deleteSignature('coordenador'),
                        child: const Text('Apagar'),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ReportFormPage extends StatefulWidget {
  const ReportFormPage({super.key});

  @override
  State<ReportFormPage> createState() => _ReportFormPageState();
}

class _ReportFormPageState extends State<ReportFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _dateFormat = DateFormat('dd/MM/yyyy');
  final _client = TextEditingController();
  final _bairro = TextEditingController();
  final _rua = TextEditingController();
  final _numero = TextEditingController();
  final _equipamento = TextEditingController();
  final _numeroCliente = TextEditingController();
  final _observacao = TextEditingController();
  final Map<String, bool> _tipos = {
    'Troca': false,
    'Assistncia': false,
    'Atendimento': false,
    'Outros': false,
  };

  DateTime _dataManutencao = DateTime.now();
  Uint8List? _assinatura;
  bool _saving = false;

  int get _camposPreenchidos {
    var total = 0;
    for (final controller in [
      _client,
      _bairro,
      _rua,
      _numero,
      _equipamento,
      _numeroCliente,
      _observacao,
    ]) {
      if (controller.text.trim().isNotEmpty) total++;
    }
    if (_tipos.values.any((value) => value)) total++;
    if (_assinatura != null) total++;
    return total;
  }

  @override
  void initState() {
    super.initState();
    for (final controller in [
      _client,
      _bairro,
      _rua,
      _numero,
      _equipamento,
      _numeroCliente,
      _observacao,
    ]) {
      controller.addListener(_refreshProgress);
    }
  }

  @override
  void dispose() {
    for (final controller in [
      _client,
      _bairro,
      _rua,
      _numero,
      _equipamento,
      _numeroCliente,
      _observacao,
    ]) {
      controller.removeListener(_refreshProgress);
    }
    _client.dispose();
    _bairro.dispose();
    _rua.dispose();
    _numero.dispose();
    _equipamento.dispose();
    _numeroCliente.dispose();
    _observacao.dispose();
    super.dispose();
  }

  void _refreshProgress() {
    if (mounted) setState(() {});
  }

  Future<void> _selecionarData() async {
    final picked = await showDatePicker(
      context: context,
      locale: const Locale('pt', 'BR'),
      initialDate: _dataManutencao,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _dataManutencao = picked);
    }
  }

  Future<void> _abrirAssinatura() async {
    final assinatura = await Navigator.of(context).push<Uint8List?>(
      MaterialPageRoute<Uint8List?>(builder: (_) => const SignaturePage()),
    );
    if (assinatura != null) {
      setState(() => _assinatura = assinatura);
    }
  }

  Future<void> _salvarGerarPdf() async {
    if (!_formKey.currentState!.validate()) return;
    final tipos = _tipos.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();
    if (tipos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecione ao menos um tipo de atendimento.'),
        ),
      );
      return;
    }
    if (_assinatura == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Adicione a assinatura do cliente.')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final report = ReportRecord(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        client: _client.text.trim(),
        bairro: _bairro.text.trim(),
        rua: _rua.text.trim(),
        numero: _numero.text.trim(),
        equipamento: _equipamento.text.trim(),
        dataManutencao: _dataManutencao,
        numeroCliente: _numeroCliente.text.trim(),
        tipos: tipos,
        observacao: _observacao.text.trim(),
        assinaturaBase64: base64Encode(_assinatura!),
        criadoEm: DateTime.now(),
      );

      await ReportStore.save(report);
      final pdfBytes = await PdfService.build(report, _assinatura!);
      final file = await PdfService.save(report, pdfBytes);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Relatório salvo em ${file.path}')),
      );
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PdfPage(pdfBytes: pdfBytes, path: file.path),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = _camposPreenchidos / 9;
    return Scaffold(
      appBar: AppBar(title: const Text('Relatório Técnico de Manutenção')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            physics: const BouncingScrollPhysics(),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppBrand.black, AppBrand.blackSoft],
                  ),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Preencha os dados do atendimento',
                      style: TextStyle(
                        color: AppBrand.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Fluxo pensado para coleta rápida em campo, com assinatura e geração imediata do PDF.',
                      style: TextStyle(
                        color: AppBrand.white.withValues(alpha: 0.78),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: progress.clamp(0, 1),
                        minHeight: 10,
                        backgroundColor: AppBrand.white.withValues(alpha: 0.15),
                        color: AppBrand.red,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '% do relatório preenchido',
                      style: TextStyle(
                        color: AppBrand.white.withValues(alpha: 0.78),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SectionCard(
                title: 'Dados do cliente',
                titleColor: AppBrand.red,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _client,
                      decoration: const InputDecoration(labelText: 'Cliente'),
                      validator: requiredField,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _bairro,
                            decoration: const InputDecoration(
                              labelText: 'Bairro',
                            ),
                            validator: requiredField,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            controller: _rua,
                            decoration: const InputDecoration(labelText: 'Rua'),
                            validator: requiredField,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _numero,
                            decoration: const InputDecoration(
                              labelText: 'Número',
                            ),
                            validator: requiredField,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            controller: _numeroCliente,
                            decoration: const InputDecoration(
                              labelText: 'Número do cliente',
                            ),
                            validator: requiredField,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SectionCard(
                title: 'Atendimento técnico',
                titleColor: AppBrand.red,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _equipamento,
                      decoration: const InputDecoration(
                        labelText: 'Equipamento',
                      ),
                      validator: requiredField,
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: _selecionarData,
                      borderRadius: BorderRadius.circular(16),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Data de manutenção',
                          suffixIcon: Icon(Icons.calendar_month_outlined),
                        ),
                        child: Text(_dateFormat.format(_dataManutencao)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Tipo de atendimento',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: _tipos.keys.map((tipo) {
                        final selected = _tipos[tipo] ?? false;
                        return FilterChip(
                          selected: selected,
                          label: Text(tipo),
                          avatar: Icon(
                            selected ? Icons.check_circle : Icons.build_circle,
                            size: 18,
                            color: selected
                                ? AppBrand.red
                                : const Color(0xFF6A7B85),
                          ),
                          selectedColor: AppBrand.red.withValues(alpha: 0.12),
                          side: BorderSide(
                            color: selected
                                ? AppBrand.red
                                : const Color(0xFFD7E0E8),
                          ),
                          onSelected: (value) =>
                              setState(() => _tipos[tipo] = value),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _observacao,
                      minLines: 5,
                      maxLines: 7,
                      validator: requiredField,
                      decoration: const InputDecoration(
                        labelText: 'Observação',
                        alignLabelWithHint: true,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SectionCard(
                title: 'Assinatura do cliente',
                titleColor: AppBrand.red,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    RepaintBoundary(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        height: 190,
                        decoration: BoxDecoration(
                          color: AppBrand.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: _assinatura == null
                                ? const Color(0xFFD7E0E8)
                                : AppBrand.red,
                            width: _assinatura == null ? 1 : 1.4,
                          ),
                        ),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          child: _assinatura == null
                              ? const Center(
                                  key: ValueKey('empty-signature'),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.border_color_rounded,
                                        size: 32,
                                        color: Color(0xFF6A7B85),
                                      ),
                                      SizedBox(height: 10),
                                      Text('Nenhuma assinatura capturada'),
                                    ],
                                  ),
                                )
                              : ClipRRect(
                                  key: const ValueKey('filled-signature'),
                                  borderRadius: BorderRadius.circular(18),
                                  child: Image.memory(
                                    _assinatura!,
                                    fit: BoxFit.contain,
                                    filterQuality: FilterQuality.medium,
                                    gaplessPlayback: true,
                                  ),
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.tonalIcon(
                      onPressed: _abrirAssinatura,
                      icon: Icon(
                        _assinatura == null
                            ? Icons.draw_outlined
                            : Icons.edit_outlined,
                      ),
                      label: Text(
                        _assinatura == null
                            ? 'Abrir tela de assinatura'
                            : 'Refazer assinatura',
                      ),
                      style: FilledButton.styleFrom(
                        foregroundColor: AppBrand.red,
                        backgroundColor: AppBrand.surfaceMuted.withValues(
                          alpha: 0.65,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: FilledButton.icon(
                  key: ValueKey(_saving),
                  onPressed: _saving ? null : _salvarGerarPdf,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppBrand.red,
                    foregroundColor: AppBrand.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                  ),
                  icon: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppBrand.white,
                          ),
                        )
                      : const Icon(Icons.picture_as_pdf_outlined),
                  label: Text(
                    _saving ? 'Gerando PDF...' : 'Salvar dados e gerar PDF',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ReportsList extends StatefulWidget {
  const ReportsList({super.key});

  @override
  State<ReportsList> createState() => _ReportsListState();
}

class _ReportsListState extends State<ReportsList> {
  late Future<List<ReportRecord>> _future;

  @override
  void initState() {
    super.initState();
    _future = ReportStore.load();
  }

  Future<void> _reload() async {
    setState(() => _future = ReportStore.load());
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd/MM/yyyy');
    return FutureBuilder<List<ReportRecord>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snapshot.data ?? [];
        if (items.isEmpty) {
          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView(
              children: const [
                SizedBox(height: 220),
                Center(child: Text('Nenhum relatório salvo ainda.')),
              ],
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: _reload,
          child: ListView.separated(
            padding: const EdgeInsets.all(20),
            physics: const BouncingScrollPhysics(),
            itemCount: items.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = items[index];
              return Card(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFE0E7EC)),
                  ),
                  child: ExpansionTile(
                    leading: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppBrand.red.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.description_outlined,
                        color: AppBrand.red,
                      ),
                    ),
                    title: Text(
                      item.client,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '${item.equipamento} - ${fmt.format(item.dataManutencao)}',
                      ),
                    ),
                    childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: item.tipos
                            .map(
                              (tipo) => Chip(
                                label: Text(tipo),
                                side: BorderSide.none,
                                backgroundColor: const Color(0xFFF0F5F8),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 14),
                      InfoRow(label: 'Endereço', value: item.endereco),
                      InfoRow(
                        label: 'Número do cliente',
                        value: item.numeroCliente,
                      ),
                      InfoRow(label: 'Observação', value: item.observacao),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class CertificatesList extends StatefulWidget {
  const CertificatesList({super.key});

  @override
  State<CertificatesList> createState() => _CertificatesListState();
}

class _CertificatesListState extends State<CertificatesList> {
  late Future<List<CertificateRecord>> _future;

  @override
  void initState() {
    super.initState();
    _future = ReportStore.loadCertificates();
  }

  Future<void> _reload() async {
    setState(() => _future = ReportStore.loadCertificates());
  }

  Future<void> _openSavedCertificate(CertificateRecord item) async {
    try {
      final bundle = await PdfService.buildCertificateBundle(record: item);
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PdfPage(
            pdfBytes: bundle.previewBytes,
            path: 'Historico_${item.nome}',
            certificateRecord: item,
            extraPdfAttachments: [
              PdfAttachment(
                filename: 'carteirinha_${item.nome}.pdf',
                bytes: bundle.carteirinhaBytes,
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Nao foi possivel abrir o certificado salvo: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<CertificateRecord>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snapshot.data ?? [];
        if (items.isEmpty) {
          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView(
              children: const [
                SizedBox(height: 220),
                Center(child: Text('Nenhum certificado salvo ainda.')),
              ],
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: _reload,
          child: ListView.separated(
            padding: const EdgeInsets.all(20),
            physics: const BouncingScrollPhysics(),
            itemCount: items.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = items[index];
              return Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.badge_outlined,
                    color: AppBrand.red,
                  ),
                  title: Text(
                    item.nome,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('${item.treinamento} - ${item.data}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.picture_as_pdf_outlined),
                        tooltip: 'Abrir PDF salvo',
                        onPressed: () => _openSavedCertificate(item),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit),
                        tooltip: 'Editar dados',
                        onPressed: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => DocumentFormPage(record: item),
                            ),
                          );
                          _reload();
                        },
                      ),
                    ],
                  ),
                  onTap: () => _openSavedCertificate(item),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class SignaturePage extends StatefulWidget {
  const SignaturePage({super.key});

  @override
  State<SignaturePage> createState() => _SignaturePageState();
}

class _SignaturePageState extends State<SignaturePage> {
  final _controller = SignatureController(
    penStrokeWidth: 3,
    penColor: AppBrand.black,
    exportBackgroundColor: Colors.white,
  );
  bool _landscapeOnly = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
      DeviceOrientation.portraitUp,
    ]);
  }

  @override
  void dispose() {
    _controller.dispose();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    super.dispose();
  }

  Future<void> _confirmar() async {
    if (_controller.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Faa a assinatura antes de confirmar.')),
      );
      return;
    }
    final bytes = await _controller.toPngBytes();
    if (!mounted || bytes == null) return;
    Navigator.of(context).pop(bytes);
  }

  Future<void> _toggleOrientationMode() async {
    final nextLandscape = !_landscapeOnly;
    await SystemChrome.setPreferredOrientations(
      nextLandscape
          ? const [
              DeviceOrientation.landscapeLeft,
              DeviceOrientation.landscapeRight,
            ]
          : const [DeviceOrientation.portraitUp],
    );
    if (mounted) {
      setState(() => _landscapeOnly = nextLandscape);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Assinatura'),
        actions: [
          IconButton(
            tooltip: _landscapeOnly ? 'Voltar para retrato' : 'Deitar tela',
            onPressed: _toggleOrientationMode,
            icon: Icon(
              _landscapeOnly
                  ? Icons.stay_current_portrait
                  : Icons.stay_current_landscape,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFD7E0E8)),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Signature(
                      controller: _controller,
                      backgroundColor: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _landscapeOnly
                    ? 'Modo paisagem ativo. A assinatura será ajustada automaticamente para o certificado.'
                    : 'Se preferir, toque no ícone no topo para assinar com a tela deitada.',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: const Color(0xFF5C6C75)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _controller.clear,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Limpar'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _confirmar,
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('OK'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PdfPage extends StatefulWidget {
  const PdfPage({
    super.key,
    required this.pdfBytes,
    required this.path,
    this.certificateRecord,
    this.extraPdfAttachments = const [],
  });

  final Uint8List pdfBytes;
  final String path;
  final CertificateRecord? certificateRecord;
  final List<PdfAttachment> extraPdfAttachments;

  @override
  State<PdfPage> createState() => _PdfPageState();
}

class _PdfPageState extends State<PdfPage> {
  bool _isSharing = false;
  bool _isUploading = false;

  Future<File> _savePdfTemporarily() async {
    final dir = await getTemporaryDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final filename =
        'certificado_${widget.certificateRecord?.nome ?? 'documento'}_$timestamp.pdf'
            .replaceAll(RegExp(r'[^a-zA-Z0-9_.-]'), '_');
    final file = File('${dir.path}/$filename');
    await file.writeAsBytes(widget.pdfBytes);
    return file;
  }

  Future<File> _saveAttachmentTemporarily(PdfAttachment item) async {
    final dir = await getTemporaryDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final safe = item.filename.replaceAll(RegExp(r'[^a-zA-Z0-9_.-]'), '_');
    final file = File('${dir.path}/${timestamp}_$safe');
    await file.writeAsBytes(item.bytes, flush: true);
    return file;
  }

  Future<List<XFile>> _buildShareFiles() async {
    final files = <XFile>[];
    final mainFile = await _savePdfTemporarily();
    files.add(XFile(mainFile.path, mimeType: 'application/pdf'));
    for (final item in widget.extraPdfAttachments) {
      final file = await _saveAttachmentTemporarily(item);
      files.add(XFile(file.path, mimeType: 'application/pdf'));
    }
    return files;
  }

  Future<String?> _selectShareVariant({
    required String title,
    required String subtitle,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(title: Text(title), subtitle: Text(subtitle)),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf_rounded),
              title: const Text('Certificado'),
              subtitle: const Text(
                'Envia um unico PDF com o documento gerado.',
              ),
              onTap: () => Navigator.of(context).pop('certificado'),
            ),
            if (widget.extraPdfAttachments.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.badge_rounded),
                title: const Text('Carteirinha'),
                subtitle: const Text('Envia somente a carteirinha em PDF.'),
                onTap: () => Navigator.of(context).pop('carteirinha'),
              ),
            if (widget.extraPdfAttachments.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.folder_zip_rounded),
                title: const Text('Ambos'),
                subtitle: const Text(
                  'Envia certificado e carteirinha separadamente.',
                ),
                onTap: () => Navigator.of(context).pop('todos'),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _openForEditingSelection() async {
    final selected = await _selectShareVariant(
      title: 'Abrir para editar/assinar',
      subtitle: 'Escolha qual PDF deseja enviar para um app compatível.',
    );

    if (!mounted || selected == null) return;
    await _shareForEditing(selected);
  }

  Future<void> _shareForEditing(String selection) async {
    try {
      setState(() => _isSharing = true);
      final files = <XFile>[];

      if (selection == 'certificado' || selection == 'todos') {
        final mainFile = await _savePdfTemporarily();
        files.add(XFile(mainFile.path, mimeType: 'application/pdf'));
      }

      if (selection == 'carteirinha' || selection == 'todos') {
        for (final item in widget.extraPdfAttachments) {
          final file = await _saveAttachmentTemporarily(item);
          files.add(XFile(file.path, mimeType: 'application/pdf'));
        }
      }

      if (files.isEmpty) return;

      final nome = widget.certificateRecord?.nome ?? 'documento';
      await Share.shareXFiles(
        files,
        subject: 'PDF para edicao/assinatura - $nome',
        text:
            'Abra este PDF em um aplicativo compativel para editar, preencher ou assinar.',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao abrir para edicao: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  Future<void> _uploadGeneratedFiles() async {
    try {
      setState(() => _isUploading = true);

      final record = widget.certificateRecord;
      PdfUploadService.configure(
        empresa: record?.empresa ?? 'SEM_EMPRESA',
        colaborador: record?.nome ?? 'SEM_COLABORADOR',
      );

      final results = <PdfUploadResult>[];
      final mainFile = await _savePdfTemporarily();
      results.add(await uploadPdf(mainFile.path));

      for (final item in widget.extraPdfAttachments) {
        final file = await _saveAttachmentTemporarily(item);
        results.add(await uploadPdf(file.path));
      }

      final successCount = results.where((result) => result.success).length;
      final failureCount = results.length - successCount;

      if (!mounted) return;

      final firstFailure = results.cast<PdfUploadResult?>().firstWhere(
        (result) => result != null && !result.success,
        orElse: () => null,
      );

      final message = failureCount == 0
          ? 'Arquivos enviados com sucesso para o servidor.'
          : 'Envio concluido com $successCount sucesso(s) e $failureCount falha(s). ${firstFailure?.message ?? ''}';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message.trim()),
          backgroundColor: failureCount == 0 ? Colors.green : AppBrand.redDark,
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao enviar para o servidor: $e'),
            backgroundColor: AppBrand.redDark,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  Future<void> _shareViaWhatsApp() async {
    try {
      setState(() => _isSharing = true);
      final selected = await _selectShareVariant(
        title: 'Compartilhar no WhatsApp',
        subtitle: 'Escolha se deseja enviar um arquivo ou os dois PDFs.',
      );
      if (!mounted || selected == null) return;

      final files = <XFile>[];
      if (selected == 'certificado' || selected == 'todos') {
        final mainFile = await _savePdfTemporarily();
        files.add(XFile(mainFile.path, mimeType: 'application/pdf'));
      }
      if (selected == 'carteirinha' || selected == 'todos') {
        for (final item in widget.extraPdfAttachments) {
          final file = await _saveAttachmentTemporarily(item);
          files.add(XFile(file.path, mimeType: 'application/pdf'));
        }
      }
      if (files.isEmpty) return;

      final nome = widget.certificateRecord?.nome ?? 'Certificado';
      await Share.shareXFiles(
        files,
        text: 'Confira meu certificado/carteirinha RAPK: $nome',
        subject: 'Certificado/Carteirinha - $nome',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erro ao compartilhar: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  Future<void> _shareViaEmail() async {
    try {
      setState(() => _isSharing = true);
      final files = await _buildShareFiles();
      await Share.shareXFiles(
        files,
        subject:
            'Certificado/Carteirinha RAPK - ${widget.certificateRecord?.nome}',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erro ao compartilhar: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PDF Gerado'),
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Abrir para editar/assinar',
            onPressed: (_isSharing || _isUploading)
                ? null
                : _openForEditingSelection,
            icon: const Icon(Icons.drive_file_rename_outline_rounded),
          ),
          IconButton(
            tooltip: 'Enviar para servidor',
            onPressed: (_isSharing || _isUploading)
                ? null
                : _uploadGeneratedFiles,
            icon: _isUploading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.cloud_upload_rounded),
          ),
        ],
      ),
      floatingActionButton: (_isSharing || _isUploading)
          ? null
          : Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  FloatingActionButton.extended(
                    heroTag: 'upload',
                    onPressed: _uploadGeneratedFiles,
                    backgroundColor: AppBrand.blackSoft,
                    icon: const Icon(Icons.cloud_upload_rounded),
                    label: const Text('Servidor'),
                  ),
                  const SizedBox(width: 12),
                  FloatingActionButton.extended(
                    heroTag: 'whatsapp',
                    onPressed: _shareViaWhatsApp,
                    backgroundColor: const Color(0xFF25D366),
                    icon: const Icon(Icons.chat_rounded),
                    label: const Text('WhatsApp'),
                  ),
                  const SizedBox(width: 12),
                  FloatingActionButton.extended(
                    heroTag: 'email',
                    onPressed: _shareViaEmail,
                    backgroundColor: AppBrand.red,
                    icon: const Icon(Icons.email_rounded),
                    label: const Text('Email'),
                  ),
                ],
              ),
            ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppBrand.blackSoft,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Documento gerado',
                  style: TextStyle(
                    color: AppBrand.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.path,
                  style: const TextStyle(color: AppBrand.white, fontSize: 13),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Expanded(
            child: (_isSharing || _isUploading)
                ? const Center(child: CircularProgressIndicator())
                : PdfPreview(
                    canChangeOrientation: false,
                    canChangePageFormat: false,
                    build: (_) async => widget.pdfBytes,
                  ),
          ),
        ],
      ),
    );
  }
}

class PdfAttachment {
  const PdfAttachment({required this.filename, required this.bytes});

  final String filename;
  final Uint8List bytes;
}

class CertificateRecord {
  CertificateRecord({
    required this.id,
    required this.nome,
    required this.cpf,
    required this.data,
    required this.treinamento,
    required this.empresa,
    required this.endereco,
    required this.cargaHoraria,
    required this.alturaMaquina,
    required this.funcaoColaborador,
    required this.tipoGrupo,
    required this.nomeInstrutor,
    required this.cargoInstrutor,
    required this.nomeCoordenador,
    required this.cargoCoordenador,
    required this.assinaturaParticipanteBase64,
    required this.assinaturaCoordenadorBase64,
    required this.criadoEm,
  });

  final String id;
  final String nome;
  final String cpf;
  final String data;
  final String treinamento;
  final String empresa;
  final String endereco;
  final String cargaHoraria;
  final String alturaMaquina;
  final String funcaoColaborador;
  final String tipoGrupo;

  /// Nome de quem ministra o treinamento (modelo Word).
  final String nomeInstrutor;
  final String cargoInstrutor;

  /// Coordenador de manutenção (texto padrão no app).
  final String nomeCoordenador;
  final String cargoCoordenador;

  /// Assinaturas embutidas no documento (somente dentro do JSON do certificado).
  final String assinaturaParticipanteBase64;
  final String assinaturaCoordenadorBase64;
  final DateTime criadoEm;

  Map<String, dynamic> toJson() => {
    'id': id,
    'nome': nome,
    'cpf': cpf,
    'data': data,
    'treinamento': treinamento,
    'empresa': empresa,
    'endereco': endereco,
    'cargaHoraria': cargaHoraria,
    'alturaMaquina': alturaMaquina,
    'funcaoColaborador': funcaoColaborador,
    'tipoGrupo': tipoGrupo,
    'nomeInstrutor': nomeInstrutor,
    'cargoInstrutor': cargoInstrutor,
    'nomeCoordenador': nomeCoordenador,
    'cargoCoordenador': cargoCoordenador,
    'assinaturaParticipanteBase64': assinaturaParticipanteBase64,
    'assinaturaCoordenadorBase64': assinaturaCoordenadorBase64,
    'criadoEm': criadoEm.toIso8601String(),
  };

  factory CertificateRecord.fromJson(Map<String, dynamic> json) =>
      CertificateRecord(
        id: json['id'] as String,
        nome: json['nome'] as String,
        cpf: json['cpf'] as String,
        data: json['data'] as String,
        treinamento: json['treinamento'] as String,
        empresa: json['empresa'] as String,
        endereco: json['endereco'] as String,
        cargaHoraria: json['cargaHoraria'] as String? ?? '08 HORAS',
        alturaMaquina: json['alturaMaquina'] as String? ?? '',
        funcaoColaborador: json['funcaoColaborador'] as String? ?? '',
        tipoGrupo: json['tipoGrupo'] as String? ?? '',
        nomeInstrutor: json['nomeInstrutor'] as String? ?? 'Instrutor',
        cargoInstrutor:
            json['cargoInstrutor'] as String? ?? 'Instrutor de Treinamento',
        nomeCoordenador:
            json['nomeCoordenador'] as String? ?? 'Flaviano Queiroz',
        cargoCoordenador:
            json['cargoCoordenador'] as String? ?? 'Coordenador de Manutenção',
        assinaturaParticipanteBase64:
            json['assinaturaParticipanteBase64'] as String? ?? '',
        assinaturaCoordenadorBase64:
            json['assinaturaCoordenadorBase64'] as String? ?? '',
        criadoEm: DateTime.parse(json['criadoEm'] as String),
      );
}

class ReportRecord {
  ReportRecord({
    required this.id,
    required this.client,
    required this.bairro,
    required this.rua,
    required this.numero,
    required this.equipamento,
    required this.dataManutencao,
    required this.numeroCliente,
    required this.tipos,
    required this.observacao,
    required this.assinaturaBase64,
    required this.criadoEm,
  });

  final String id;
  final String client;
  final String bairro;
  final String rua;
  final String numero;
  final String equipamento;
  final DateTime dataManutencao;
  final String numeroCliente;
  final List<String> tipos;
  final String observacao;
  final String assinaturaBase64;
  final DateTime criadoEm;

  String get signatureBase64 => assinaturaBase64;
  String get endereco => '$rua, $numero - $bairro';

  Map<String, dynamic> toJson() => {
    'id': id,
    'client': client,
    'bairro': bairro,
    'rua': rua,
    'numero': numero,
    'equipamento': equipamento,
    'dataManutencao': dataManutencao.toIso8601String(),
    'numeroCliente': numeroCliente,
    'tipos': tipos,
    'observacao': observacao,
    'assinaturaBase64': assinaturaBase64,
    'criadoEm': criadoEm.toIso8601String(),
  };

  factory ReportRecord.fromJson(Map<String, dynamic> json) => ReportRecord(
    id: json['id'] as String,
    client: json['client'] as String,
    bairro: json['bairro'] as String,
    rua: json['rua'] as String,
    numero: json['numero'] as String,
    equipamento: json['equipamento'] as String,
    dataManutencao: DateTime.parse(json['dataManutencao'] as String),
    numeroCliente: json['numeroCliente'] as String,
    tipos: List<String>.from(json['tipos'] as List<dynamic>),
    observacao: json['observacao'] as String,
    assinaturaBase64: json['assinaturaBase64'] as String,
    criadoEm: DateTime.parse(json['criadoEm'] as String),
  );
}

/// Valores reutilizados ao abrir um certificado novo (último uso do usuário).
class CertificateFieldDefaults {
  const CertificateFieldDefaults({
    required this.nomeInstrutor,
    required this.cargoInstrutor,
    required this.nomeCoordenador,
    required this.cargoCoordenador,
  });

  final String nomeInstrutor;
  final String cargoInstrutor;
  final String nomeCoordenador;
  final String cargoCoordenador;

  Map<String, dynamic> toJson() => {
    'nomeInstrutor': nomeInstrutor,
    'cargoInstrutor': cargoInstrutor,
    'nomeCoordenador': nomeCoordenador,
    'cargoCoordenador': cargoCoordenador,
  };

  factory CertificateFieldDefaults.fromJson(Map<String, dynamic> json) =>
      CertificateFieldDefaults(
        nomeInstrutor: json['nomeInstrutor'] as String? ?? '',
        cargoInstrutor:
            json['cargoInstrutor'] as String? ?? 'Instrutor de Treinamento',
        nomeCoordenador:
            json['nomeCoordenador'] as String? ?? 'Flaviano Queiroz',
        cargoCoordenador:
            json['cargoCoordenador'] as String? ?? 'Coordenador de Manutenção',
      );
}

class ReportStore {
  static const key = 'saved_reports';
  static const certKey = 'saved_certificates';
  static const certFieldDefaultsKey = 'cert_field_defaults';
  static const coordSigKey = 'coord_sig';
  static const instrSigKey = 'instr_sig';

  static Future<CertificateFieldDefaults> loadCertificateFieldDefaults() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(certFieldDefaultsKey);
    if (raw == null || raw.isEmpty) {
      return const CertificateFieldDefaults(
        nomeInstrutor: '',
        cargoInstrutor: 'Instrutor de Treinamento',
        nomeCoordenador: 'Flaviano Queiroz',
        cargoCoordenador: 'Coordenador de Manutenção',
      );
    }
    try {
      return CertificateFieldDefaults.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (_) {
      return const CertificateFieldDefaults(
        nomeInstrutor: '',
        cargoInstrutor: 'Instrutor de Treinamento',
        nomeCoordenador: 'Flaviano Queiroz',
        cargoCoordenador: 'Coordenador de Manutenção',
      );
    }
  }

  static Future<void> saveCertificateFieldDefaults(
    CertificateFieldDefaults defaults,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(certFieldDefaultsKey, jsonEncode(defaults.toJson()));
  }

  static Future<void> save(ReportRecord report) async {
    final prefs = await SharedPreferences.getInstance();
    final items = await load();
    items.removeWhere((e) => e.id == report.id);
    items.insert(0, report);
    await prefs.setStringList(
      key,
      items.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }

  static Future<List<ReportRecord>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(key) ?? <String>[];
    return list
        .map(
          (e) => ReportRecord.fromJson(jsonDecode(e) as Map<String, dynamic>),
        )
        .toList();
  }

  static Future<void> saveCertificate(CertificateRecord cert) async {
    final prefs = await SharedPreferences.getInstance();
    final items = await loadCertificates();
    items.removeWhere((e) => e.id == cert.id);
    items.insert(0, cert);
    await prefs.setStringList(
      certKey,
      items.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }

  /// Limpa certificados mais antigos que 30 dias automaticamente
  static Future<void> cleanupOldCertificates() async {
    final items = await loadCertificates();
    final now = DateTime.now();
    final thirtyDaysAgo = now.subtract(const Duration(days: 30));

    final updatedItems = items.where((cert) {
      return cert.criadoEm.isAfter(thirtyDaysAgo);
    }).toList();

    if (updatedItems.length != items.length) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        certKey,
        updatedItems.map((e) => jsonEncode(e.toJson())).toList(),
      );
    }
  }

  /// Limpa relatórios mais antigos que 30 dias automaticamente
  static Future<void> cleanupOldReports() async {
    final items = await load();
    final now = DateTime.now();
    final thirtyDaysAgo = now.subtract(const Duration(days: 30));

    final updatedItems = items.where((report) {
      return report.criadoEm.isAfter(thirtyDaysAgo);
    }).toList();

    if (updatedItems.length != items.length) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        key,
        updatedItems.map((e) => jsonEncode(e.toJson())).toList(),
      );
    }
  }

  static Future<List<CertificateRecord>> loadCertificates() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(certKey) ?? <String>[];
    return list
        .map(
          (e) =>
              CertificateRecord.fromJson(jsonDecode(e) as Map<String, dynamic>),
        )
        .toList();
  }

  static Future<void> saveSignature(String type, Uint8List signature) async {
    final prefs = await SharedPreferences.getInstance();
    final k = type == 'coordenador' ? coordSigKey : instrSigKey;
    await prefs.setString(k, base64Encode(signature));
  }

  static Future<void> deleteSignature(String type) async {
    final prefs = await SharedPreferences.getInstance();
    final k = type == 'coordenador' ? coordSigKey : instrSigKey;
    await prefs.remove(k);
  }

  static Future<Uint8List?> loadSignature(String type) async {
    final prefs = await SharedPreferences.getInstance();
    final k = type == 'coordenador' ? coordSigKey : instrSigKey;
    final b64 = prefs.getString(k);
    if (b64 == null) return null;
    return base64Decode(b64);
  }
}

/// Certificado + carteirinha: PDF combinado para pré-visualização e dois PDFs para compartilhar.
class CertificatePdfBundle {
  const CertificatePdfBundle({
    required this.previewBytes,
    required this.certificadoBytes,
    required this.carteirinhaBytes,
  });

  final Uint8List previewBytes;
  final Uint8List certificadoBytes;
  final Uint8List carteirinhaBytes;
}

class PdfService {
  static final _fmt = DateFormat('dd/MM/yyyy');
  static const _footerText =
      'Praa Chu, 100 - Bairro Joo Pinheiro, Belo Horizonte - MG, CEP: 30.530.120';
  static const _logoAssetPath = 'assets/images/Logo.png';
  static pw.MemoryImage? _cachedCardTemplateFromHtml;

  static Future<Uint8List> build(
    ReportRecord report,
    Uint8List assinatura,
  ) async {
    final doc = pw.Document();
    final normalizedSignature = await _normalizeSignatureForPdf(assinatura);
    final signatureImage = pw.MemoryImage(normalizedSignature);
    final logoImage = await _tryLoadMemoryImage(_logoAssetPath);
    doc.addPage(
      pw.MultiPage(
        margin: const pw.EdgeInsets.fromLTRB(28, 28, 28, 42),
        footer: (context) => pw.Padding(
          padding: const pw.EdgeInsets.only(top: 10),
          child: pw.Column(
            mainAxisSize: pw.MainAxisSize.min,
            children: [
              pw.Divider(color: PdfColor.fromHex('#D7E0E8'), height: 1),
              pw.SizedBox(height: 8),
              pw.Text(
                _footerText,
                textAlign: pw.TextAlign.center,
                style: pw.TextStyle(
                  fontSize: 9,
                  color: PdfColor.fromHex('#5C6C75'),
                ),
              ),
            ],
          ),
        ),
        build: (_) => [
          pw.Container(
            padding: const pw.EdgeInsets.all(18),
            decoration: pw.BoxDecoration(
              gradient: pw.LinearGradient(
                colors: [
                  PdfColor.fromInt(0xFF1C1C1C),
                  PdfColor.fromInt(0xFFB71C1C),
                ],
              ),
              borderRadius: pw.BorderRadius.circular(12),
            ),
            child: pw.Row(
              children: [
                if (logoImage != null)
                  pw.Container(
                    width: 84,
                    height: 84,
                    padding: const pw.EdgeInsets.all(8),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.white,
                      borderRadius: pw.BorderRadius.circular(14),
                    ),
                    child: pw.Image(logoImage, fit: pw.BoxFit.contain),
                  ),
                if (logoImage != null) pw.SizedBox(width: 18),
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'RELATÓRIO TÉCNICO DE MANUTENÇÃO',
                        style: pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 20,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 6),
                      pw.Text(
                        'Documento emitido pelo aplicativo mobile.',
                        style: const pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 18),
          _pdfBox('Dados do cliente', [
            _pdfInfo('Cliente', report.client),
            _pdfInfo('Endereço', report.endereco),
            _pdfInfo('Número do cliente', report.numeroCliente),
          ]),
          pw.SizedBox(height: 12),
          _pdfBox('Informações do atendimento', [
            _pdfInfo('Equipamento', report.equipamento),
            _pdfInfo('Data de manutenção', _fmt.format(report.dataManutencao)),
            _pdfInfo('Tipo de atendimento', report.tipos.join(', ')),
          ]),
          pw.SizedBox(height: 12),
          _pdfBox('Observação', [
            pw.Text(
              report.observacao,
              style: const pw.TextStyle(fontSize: 11, lineSpacing: 4),
            ),
          ]),
          pw.SizedBox(height: 12),
          _pdfBox('Assinatura do cliente', [
            pw.Container(
              height: 120,
              width: double.infinity,
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColor.fromHex('#BCCAD3')),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Image(signatureImage, fit: pw.BoxFit.contain),
            ),
          ]),
          pw.SizedBox(height: 18),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Text('Emitido em ${_fmt.format(report.criadoEm)}'),
          ),
        ],
      ),
    );
    return doc.save();
  }

  /// Texto do conteúdo programático conforme o modelo Word do certificado.
  static const _certConteudoProgramaticoWord = '''Conteúdo do Treinamento:

O treinamento, em conformidade com a Norma Regulamentadora (NR-18), abordou os seguintes tópicos:

- Apresentação da PEMT: Identificação das peças, componentes e funcionamento do equipamento.
- Procedimentos de Segurança: Uso correto de Equipamentos de Proteção Individual (EPIs), inspeção pré-operacional e check-list de segurança.
- Operação Segura: Manobras, posicionamento da plataforma, limites de carga e altura e procedimentos em caso de emergência.
- Manutenção: Verificação diária das condições da máquina, incluindo baterias, sistemas elétricos e hidráulicos.
- Condições de Trabalho: Análise dos riscos no local de trabalho, isolamento da área de operação e interações com outros equipamentos.''';

  static const _certConteudoProgramaticoPtBr = '''Conteúdo do Treinamento:

O treinamento, em conformidade com a Norma Regulamentadora (NR-18), abordou os seguintes tópicos:

- Apresentação da PEMT: Identificação das peças, componentes e funcionamento do equipamento.
- Procedimentos de Segurança: Uso correto de Equipamentos de Proteção Individual (EPIs), inspeção pré-operacional e check-list de segurança.
- Operação Segura: Manobras, posicionamento da plataforma, limites de carga e altura, e procedimentos em caso de emergência.
- Manutenção: Verificação diária das condições da máquina, incluindo baterias e sistemas elétricos e hidráulicos.
- Condições de Trabalho: Análise dos riscos no local de trabalho, isolamento da área de operação e interações com outros equipamentos.''';

  /// Marca: preto, branco, vermelho (logo).
  static final PdfColor _certRed = PdfColor.fromInt(0xFFB71C1C);
  static final PdfColor _certRedDark = PdfColor.fromInt(0xFF8B0000);
  static final PdfColor _certBlack = PdfColor.fromInt(0xFF0A0A0A);

  static String _pdfSafe(String value) {
    const replacements = {
      'Á': 'A',
      'À': 'A',
      'Ã': 'A',
      'Â': 'A',
      'Ä': 'A',
      'á': 'a',
      'à': 'a',
      'ã': 'a',
      'â': 'a',
      'ä': 'a',
      'É': 'E',
      'È': 'E',
      'Ê': 'E',
      'Ë': 'E',
      'é': 'e',
      'è': 'e',
      'ê': 'e',
      'ë': 'e',
      'Í': 'I',
      'Ì': 'I',
      'Î': 'I',
      'Ï': 'I',
      'í': 'i',
      'ì': 'i',
      'î': 'i',
      'ï': 'i',
      'Ó': 'O',
      'Ò': 'O',
      'Õ': 'O',
      'Ô': 'O',
      'Ö': 'O',
      'ó': 'o',
      'ò': 'o',
      'õ': 'o',
      'ô': 'o',
      'ö': 'o',
      'Ú': 'U',
      'Ù': 'U',
      'Û': 'U',
      'Ü': 'U',
      'ú': 'u',
      'ù': 'u',
      'û': 'u',
      'ü': 'u',
      'Ç': 'C',
      'ç': 'c',
      'Ñ': 'N',
      'ñ': 'n',
    };
    var result = value;
    replacements.forEach((from, to) {
      result = result.replaceAll(from, to);
    });
    return result;
  }

  static String _pdfText(String value) {
    const replacements = {
      'Ã': 'Á',
      'Ã€': 'À',
      'Ãƒ': 'Ã',
      'Ã‚': 'Â',
      'Ã„': 'Ä',
      'Ã¡': 'á',
      'Ã ': 'à',
      'Ã£': 'ã',
      'Ã¢': 'â',
      'Ã¤': 'ä',
      'Ã‰': 'É',
      'Ãˆ': 'È',
      'ÃŠ': 'Ê',
      'Ã‹': 'Ë',
      'Ã©': 'é',
      'Ã¨': 'è',
      'Ãª': 'ê',
      'Ã«': 'ë',
      'Ã': 'Í',
      'ÃŒ': 'Ì',
      'ÃŽ': 'Î',
      'Ã': 'Ï',
      'Ã­': 'í',
      'Ã¬': 'ì',
      'Ã®': 'î',
      'Ã¯': 'ï',
      'Ã“': 'Ó',
      'Ã’': 'Ò',
      'Ã•': 'Õ',
      'Ã”': 'Ô',
      'Ã–': 'Ö',
      'Ã³': 'ó',
      'Ã²': 'ò',
      'Ãµ': 'õ',
      'Ã´': 'ô',
      'Ã¶': 'ö',
      'Ãš': 'Ú',
      'Ã™': 'Ù',
      'Ã›': 'Û',
      'Ãœ': 'Ü',
      'Ãº': 'ú',
      'Ã¹': 'ù',
      'Ã»': 'û',
      'Ã¼': 'ü',
      'Ã‡': 'Ç',
      'Ã§': 'ç',
      'Ã‘': 'Ñ',
      'Ã±': 'ñ',
      'Âº': 'º',
      'Âª': 'ª',
      'Â°': '°',
      'Â': '',
    };
    var result = value;
    replacements.forEach((from, to) {
      result = result.replaceAll(from, to);
    });
    return result;
  }

  static pw.Widget _certSignatureBlock({
    pw.MemoryImage? image,
    required String title,
    required String name,
    required String role,
    PdfColor? accent,
  }) {
    final a = accent ?? _certRed;
    return pw.Container(
      padding: const pw.EdgeInsets.fromLTRB(8, 8, 8, 8),
      decoration: pw.BoxDecoration(
        color: PdfColor.fromInt(0xFFF8FAFC),
        border: pw.Border.all(color: PdfColor.fromInt(0xFFD6DCE3), width: 1),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Text(
            _pdfText(title),
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(
              fontSize: 9,
              fontWeight: pw.FontWeight.bold,
              color: a,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Container(
            height: 46,
            padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            decoration: pw.BoxDecoration(
              color: PdfColors.white,
              borderRadius: pw.BorderRadius.circular(6),
              border: pw.Border.all(color: PdfColor.fromInt(0xFFE2E8F0)),
            ),
            child: image != null
                ? pw.Image(image, fit: pw.BoxFit.contain)
                : pw.SizedBox(),
          ),
          pw.SizedBox(height: 8),
          pw.Container(height: 1.2, color: a),
          pw.SizedBox(height: 5),
          pw.Text(
            name.isEmpty ? ' ' : _pdfText(name),
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(
              fontSize: 8.2,
              fontWeight: pw.FontWeight.bold,
              color: _certBlack,
            ),
            maxLines: 2,
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            role.isEmpty ? ' ' : _pdfText(role),
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(
              fontSize: 6.8,
              color: PdfColor.fromInt(0xFF64748B),
            ),
            maxLines: 2,
          ),
        ],
      ),
    );
  }

  static pw.Widget _certSignatureSection({
    required pw.MemoryImage? instrImg,
    required pw.MemoryImage? coordImg,
    required pw.MemoryImage? partImg,
    required CertificateRecord record,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        pw.Text(
          'ASSINATURAS',
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(
            fontSize: 10,
            fontWeight: pw.FontWeight.bold,
            color: _certRedDark,
            letterSpacing: 1,
          ),
        ),
        pw.SizedBox(height: 10),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(
              child: _certSignatureBlock(
                image: instrImg,
                title: 'Instrutor',
                name: record.nomeInstrutor,
                role: record.cargoInstrutor,
                accent: _certRed,
              ),
            ),
            pw.SizedBox(width: 8),
            pw.Expanded(
              child: _certSignatureBlock(
                image: coordImg,
                title: 'Coordenador',
                name: record.nomeCoordenador,
                role: record.cargoCoordenador,
                accent: _certRedDark,
              ),
            ),
            pw.SizedBox(width: 8),
            pw.Expanded(
              child: _certSignatureBlock(
                image: partImg,
                title: 'Colaborador',
                name: record.nome,
                role: 'Operador',
                accent: _certRed,
              ),
            ),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildCertificatePage({
    required CertificateRecord record,
    required pw.MemoryImage? logoImage,
    required pw.MemoryImage? instrImg,
    required pw.MemoryImage? coordImg,
    required pw.MemoryImage? partImg,
    required String dataLocalExtenso,
    required String validadeCertificado,
  }) {
    return pw.Container(
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        border: pw.Border.all(color: _certRed, width: 2),
        borderRadius: pw.BorderRadius.circular(10),
      ),
      padding: const pw.EdgeInsets.all(28),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 14,
            ),
            decoration: pw.BoxDecoration(
              gradient: pw.LinearGradient(colors: [_certBlack, _certRedDark]),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                if (logoImage != null)
                  pw.Container(
                    padding: const pw.EdgeInsets.all(10),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.white,
                      borderRadius: pw.BorderRadius.circular(10),
                    ),
                    child: pw.SizedBox(
                      width: 88,
                      height: 56,
                      child: pw.Image(logoImage, fit: pw.BoxFit.contain),
                    ),
                  ),
                if (logoImage != null) pw.SizedBox(width: 18),
                pw.Expanded(
                  child: pw.Text(
                    'CERTIFICADO DE TREINAMENTO',
                    textAlign: pw.TextAlign.center,
                    style: pw.TextStyle(
                      color: PdfColors.white,
                      fontSize: 17,
                      fontWeight: pw.FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 18),
          pw.Text(
            _pdfText(
              'Conferimos o presente certificado a ${record.nome}, portador do CPF: ${record.cpf}, '
              'pela participação no treinamento em ${record.treinamento}, com carga horária de ${record.cargaHoraria}, '
              'realizado no dia ${record.data}, no endereço de treinamento ${record.endereco}.',
            ),
            textAlign: pw.TextAlign.justify,
            style: pw.TextStyle(
              fontSize: 11,
              lineSpacing: 1.45,
              color: _certBlack,
            ),
          ),
          pw.SizedBox(height: 12),
          pw.Container(
            height: 146,
            width: double.infinity,
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              color: PdfColor.fromInt(0xFFFAFAFA),
              borderRadius: pw.BorderRadius.circular(10),
              border: pw.Border.all(
                color: PdfColor.fromInt(0xFFE0E0E0),
                width: 1,
              ),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  _pdfText('CONTEÚDO PROGRAMÁTICO'),
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                    color: _certRedDark,
                  ),
                ),
                pw.SizedBox(height: 8),
                pw.Text(
                  _pdfText(_certConteudoProgramaticoWord),
                  textAlign: pw.TextAlign.justify,
                  style: pw.TextStyle(
                    fontSize: 7.4,
                    lineSpacing: 0.95,
                    color: _certBlack,
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 12),
          pw.Text(
            _pdfText(dataLocalExtenso),
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
              color: _certBlack,
            ),
          ),
          pw.SizedBox(height: 12),
          _certSignatureSection(
            instrImg: instrImg,
            coordImg: coordImg,
            partImg: partImg,
            record: record,
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            _pdfText(validadeCertificado),
            textAlign: pw.TextAlign.right,
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              color: _certRed,
            ),
          ),
        ],
      ),
    );
  }

  static Future<Uint8List> buildCertificateAndCard({
    required CertificateRecord record,
    required Uint8List instrSig,
    required Uint8List coordSig,
  }) async {
    final generationDate = DateTime.now();
    final validUntil = DateTime(
      generationDate.year + 2,
      generationDate.month,
      generationDate.day,
    );
    final dataLocalExtenso = _cityDateCertificadoWord(generationDate);
    final validadeCertificadoPtBr =
        'VALIDADE DO CERTIFICADO: ATÉ ${_fmt.format(validUntil)}';
    final validadeCertificado =
        'VÁLIDO ATÉ ${_fmt.format(validUntil)} (2 ANOS A PARTIR DA EMISSÃO)';

    final logoImage = await _tryLoadMemoryImage(_logoAssetPath);
    final cardBackground =
        await _tryLoadMemoryImage(
          'assets/images/carteirinha_template_exact.jpg',
        ) ??
        await _loadCardTemplateFromHtml();

    pw.MemoryImage? instrImg;
    pw.MemoryImage? partImg;
    pw.MemoryImage? coordImg;

    // Assinatura do instrutor
    if (instrSig.isNotEmpty) {
      try {
        final normalized = await _normalizeSignatureForPdf(instrSig);
        instrImg = pw.MemoryImage(normalized);
      } catch (e) {
        debugPrint('Erro ao processar assinatura do instrutor: $e');
      }
    }

    // Assinatura do participante
    if (record.assinaturaParticipanteBase64.isNotEmpty) {
      try {
        final b = base64Decode(record.assinaturaParticipanteBase64);
        if (b.isNotEmpty) {
          final normalized = await _normalizeSignatureForPdf(b);
          partImg = pw.MemoryImage(normalized);
        }
      } catch (e) {
        debugPrint('Erro ao processar assinatura do participante: $e');
      }
    }

    // Assinatura do coordenador
    if (coordSig.isNotEmpty) {
      try {
        final normalized = await _normalizeSignatureForPdf(coordSig);
        coordImg = pw.MemoryImage(normalized);
      } catch (e) {
        debugPrint('Erro ao processar assinatura salva do coordenador: $e');
      }
    } else if (record.assinaturaCoordenadorBase64.isNotEmpty) {
      try {
        final b = base64Decode(record.assinaturaCoordenadorBase64);
        if (b.isNotEmpty) {
          final normalized = await _normalizeSignatureForPdf(b);
          coordImg = pw.MemoryImage(normalized);
        }
      } catch (e) {
        debugPrint('Erro ao processar assinatura do coordenador: $e');
      }
    }

    final mainDoc = pw.Document();

    // Página 1: certificado (cores da tela principal) + logo da empresa.
    mainDoc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(36),
        build: (context) => _buildCertificatePage(
          record: record,
          logoImage: logoImage,
          instrImg: instrImg,
          coordImg: coordImg,
          partImg: partImg,
          dataLocalExtenso: dataLocalExtenso,
          validadeCertificado: validadeCertificadoPtBr,
        ),
      ),
    );

    // Página 2: Carteirinha (posicionamento sobre a imagem)
    final validadeCarteira = _fmt.format(validUntil);
    final emissaoCarteira = _fmt.format(generationDate);

    mainDoc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(1123, 794),
        margin: pw.EdgeInsets.zero,
        build: (context) => _buildProfessionalCardLayout(
          record: record,
          cardBackground: cardBackground,
          logoImage: logoImage,
          instrImg: instrImg,
          emissaoCarteira: emissaoCarteira,
          validadeCarteira: validadeCarteira,
        ),
      ),
    );

    return mainDoc.save();
  }

  static Future<CertificatePdfBundle> buildCertificateBundle({
    required CertificateRecord record,
  }) async {
    final instrSig =
        await ReportStore.loadSignature('instrutor') ?? Uint8List(0);
    final coordSig =
        await ReportStore.loadSignature('coordenador') ?? Uint8List(0);
    final previewBytes = await buildCertificateAndCard(
      record: record,
      instrSig: instrSig,
      coordSig: coordSig,
    );
    final carteirinhaBytes = await buildCardOnlyPdf(record: record);
    return CertificatePdfBundle(
      previewBytes: previewBytes,
      certificadoBytes: previewBytes,
      carteirinhaBytes: carteirinhaBytes,
    );
  }

  static Future<Uint8List> buildCardOnlyPdf({
    required CertificateRecord record,
  }) async {
    final generationDate = DateTime.now();
    final validUntil = DateTime(
      generationDate.year + 2,
      generationDate.month,
      generationDate.day,
    );
    final validadeCarteira = _fmt.format(validUntil);
    final emissaoCarteira = _fmt.format(generationDate);
    final cardBackground =
        await _tryLoadMemoryImage(
          'assets/images/carteirinha_template_exact.jpg',
        ) ??
        await _loadCardTemplateFromHtml();
    final logoImage = await _tryLoadMemoryImage(_logoAssetPath);
    final savedInstrSig = await ReportStore.loadSignature('instrutor');
    pw.MemoryImage? instrImg;
    if (savedInstrSig != null && savedInstrSig.isNotEmpty) {
      try {
        final normalized = await _normalizeSignatureForPdf(savedInstrSig);
        instrImg = pw.MemoryImage(normalized);
      } catch (e) {
        debugPrint('Erro ao processar assinatura salva do instrutor: $e');
      }
    }

    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(1123, 794),
        margin: pw.EdgeInsets.zero,
        build: (context) => _buildProfessionalCardLayout(
          record: record,
          cardBackground: cardBackground,
          logoImage: logoImage,
          instrImg: instrImg,
          emissaoCarteira: emissaoCarteira,
          validadeCarteira: validadeCarteira,
        ),
      ),
    );
    return doc.save();
  }

  static pw.Widget _buildProfessionalCardLayout({
    required CertificateRecord record,
    required pw.MemoryImage? cardBackground,
    required pw.MemoryImage? logoImage,
    required pw.MemoryImage? instrImg,
    required String emissaoCarteira,
    required String validadeCarteira,
  }) {
    // Mantido para possível uso futuro com template físico.
    final _ = cardBackground;
    final labelColor = PdfColor.fromHex('#64748B');
    final valueColor = PdfColor.fromHex('#0A0A0A');
    final surface = PdfColors.white;
    final border = PdfColor.fromHex('#D6DCE3');
    final brandRed = PdfColor.fromHex('#B71C1C');
    final brandBlack = PdfColor.fromHex('#111111');

    pw.Widget cardShell({required String title, required pw.Widget child}) {
      return pw.Container(
        width: 462,
        height: 560,
        decoration: pw.BoxDecoration(
          color: surface,
          borderRadius: pw.BorderRadius.circular(14),
          border: pw.Border.all(color: border, width: 1.2),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Container(
              height: 72,
              width: double.infinity,
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 14,
              ),
              decoration: pw.BoxDecoration(
                gradient: pw.LinearGradient(colors: [brandBlack, brandRed]),
                borderRadius: const pw.BorderRadius.only(
                  topLeft: pw.Radius.circular(13),
                  topRight: pw.Radius.circular(13),
                ),
              ),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  if (logoImage != null)
                    pw.Container(
                      width: 170,
                      height: 50,
                      padding: const pw.EdgeInsets.all(4),
                      decoration: pw.BoxDecoration(
                        color: PdfColors.white,
                        borderRadius: pw.BorderRadius.circular(6),
                      ),
                      child: pw.Image(logoImage, fit: pw.BoxFit.contain),
                    )
                  else
                    pw.Text(
                      'ACESSO',
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 13,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  pw.SizedBox(width: 12),
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      mainAxisAlignment: pw.MainAxisAlignment.center,
                      children: [
                        pw.Text(
                          _pdfText('CARTEIRINHA DE OPERADOR'),
                          maxLines: 1,
                          style: pw.TextStyle(
                            color: PdfColors.white,
                            fontSize: 12,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.SizedBox(height: 2),
                        pw.Text(
                          _pdfText(title),
                          style: pw.TextStyle(
                            color: PdfColors.white,
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.fromLTRB(18, 16, 18, 14),
              child: child,
            ),
          ],
        ),
      );
    }

    return pw.Container(
      color: PdfColor.fromHex('#F3F4F6'),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.center,
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          cardShell(
            title: 'FRENTE',
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'COLABORADOR',
                  style: pw.TextStyle(
                    fontSize: 9.5,
                    fontWeight: pw.FontWeight.bold,
                    color: labelColor,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  record.nome.toUpperCase(),
                  maxLines: 2,
                  style: pw.TextStyle(
                    fontSize: 19,
                    fontWeight: pw.FontWeight.bold,
                    color: valueColor,
                  ),
                ),
                pw.SizedBox(height: 8),
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: pw.BoxDecoration(
                    color: PdfColor.fromHex('#FFF5F5'),
                    borderRadius: pw.BorderRadius.circular(8),
                    border: pw.Border.all(color: PdfColor.fromHex('#FECACA')),
                  ),
                  child: _cardField('CPF', record.cpf, brandRed, valueColor),
                ),
                pw.SizedBox(height: 12),
                _cardField(
                  'FUNÇÃO',
                  record.funcaoColaborador.toUpperCase(),
                  labelColor,
                  valueColor,
                ),
                pw.SizedBox(height: 10),
                pw.Row(
                  children: [
                    pw.Expanded(
                      child: _cardField(
                        'EMISSÃO',
                        emissaoCarteira,
                        labelColor,
                        valueColor,
                      ),
                    ),
                    pw.SizedBox(width: 10),
                    pw.Expanded(
                      child: _cardField(
                        'VALIDADE',
                        validadeCarteira,
                        labelColor,
                        valueColor,
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 10),
                _cardField(
                  'Concluiu o treinamento no(s) equipamento(s):',
                  record.treinamento.toUpperCase(),
                  labelColor,
                  valueColor,
                ),
                pw.SizedBox(height: 12),
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    color: PdfColor.fromHex('#F8FAFC'),
                    borderRadius: pw.BorderRadius.circular(8),
                    border: pw.Border.all(color: border),
                  ),
                  child: pw.Row(
                    children: [
                      pw.Expanded(
                        child: _cardField(
                          'EMPRESA',
                          record.empresa.toUpperCase(),
                          labelColor,
                          valueColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(width: 18),
          cardShell(
            title: 'VERSO',
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'DADOS DE TREINAMENTO',
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                    color: valueColor,
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Row(
                  children: [
                    pw.Expanded(
                      child: _cardField(
                        'CARGA HORÁRIA',
                        record.cargaHoraria,
                        labelColor,
                        valueColor,
                      ),
                    ),
                    pw.SizedBox(width: 10),
                    pw.Expanded(
                      child: _cardField(
                        'ALTURA MÁQUINA',
                        record.alturaMaquina,
                        labelColor,
                        valueColor,
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 8),
                pw.Row(
                  children: [
                    pw.Expanded(
                      child: _cardField(
                        'TIPO / GRUPO',
                        record.tipoGrupo.toUpperCase(),
                        labelColor,
                        valueColor,
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 10),
                _cardField(
                  'INSTRUTOR RESPONSÁVEL',
                  record.nomeInstrutor,
                  labelColor,
                  valueColor,
                ),
                pw.SizedBox(height: 14),
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    color: PdfColor.fromHex('#FFF5F5'),
                    borderRadius: pw.BorderRadius.circular(8),
                    border: pw.Border.all(color: PdfColor.fromHex('#FECACA')),
                  ),
                  child: pw.Text(
                    _pdfText(
                      'Documento válido para identificação de colaborador capacitado conforme treinamento registrado.',
                    ),
                    style: pw.TextStyle(
                      fontSize: 9.5,
                      color: PdfColor.fromHex('#7F1D1D'),
                    ),
                  ),
                ),
                pw.SizedBox(height: 44),
                _cardSignatureField(
                  label: 'ASSINATURA DO INSTRUTOR',
                  image: instrImg,
                  border: border,
                  labelColor: labelColor,
                ),
                pw.SizedBox(height: 12),
                pw.Text(
                  _pdfText('Responsável: ${record.nomeInstrutor}'),
                  style: pw.TextStyle(
                    fontSize: 10.5,
                    fontWeight: pw.FontWeight.bold,
                    color: valueColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _cardField(
    String label,
    String value,
    PdfColor labelColor,
    PdfColor valueColor,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          _pdfText(label),
          style: pw.TextStyle(
            fontSize: 9,
            fontWeight: pw.FontWeight.bold,
            color: labelColor,
          ),
        ),
        pw.SizedBox(height: 2),
        pw.Text(
          _pdfText(value),
          maxLines: 2,
          style: pw.TextStyle(fontSize: 11, color: valueColor),
        ),
      ],
    );
  }

  static pw.Widget _cardSignatureField({
    required String label,
    required pw.MemoryImage? image,
    required PdfColor border,
    required PdfColor labelColor,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(
            fontSize: 9,
            fontWeight: pw.FontWeight.bold,
            color: labelColor,
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Container(
          width: double.infinity,
          height: 62,
          padding: const pw.EdgeInsets.all(6),
          decoration: pw.BoxDecoration(
            color: PdfColors.white,
            borderRadius: pw.BorderRadius.circular(8),
            border: pw.Border.all(color: border),
          ),
          child: image != null
              ? pw.Image(image, fit: pw.BoxFit.contain)
              : pw.Container(height: 1, color: border),
        ),
      ],
    );
  }

  static DateTime? _parseDocumentDate(String value) {
    try {
      return DateFormat('dd/MM/yyyy').parseStrict(value);
    } catch (_) {
      return null;
    }
  }

  /// Formato próximo ao Word: "16 de maio de 2023, Belo Horizonte/MG"
  static String _cityDateCertificadoWord(DateTime date) {
    final mes = DateFormat('MMMM', 'pt_BR').format(date);
    final mesCapitalizado = mes.isEmpty
        ? mes
        : '${mes[0].toUpperCase()}${mes.substring(1)}';
    return '${date.day.toString().padLeft(2, '0')} de $mesCapitalizado de ${date.year}, Belo Horizonte/MG';
  }

  static Future<File> save(ReportRecord report, Uint8List pdfBytes) async {
    final dir = await getApplicationDocumentsDirectory();
    final safe = report.client.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');
    final file = File('${dir.path}/relatorio_${safe}_${report.id}.pdf');
    return file.writeAsBytes(pdfBytes, flush: true);
  }

  static pw.Widget _pdfBox(
    String title,
    List<pw.Widget> children, {
    PdfColor? titleColor,
  }) => pw.Container(
    width: double.infinity,
    padding: const pw.EdgeInsets.all(16),
    decoration: pw.BoxDecoration(
      color: PdfColors.white,
      borderRadius: pw.BorderRadius.circular(12),
      border: pw.Border.all(color: PdfColor.fromHex('#E0E0E0')),
    ),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          title,
          style: pw.TextStyle(
            fontSize: 14,
            fontWeight: pw.FontWeight.bold,
            color: titleColor ?? PdfColor.fromInt(0xFFB71C1C),
          ),
        ),
        pw.SizedBox(height: 10),
        ...children,
      ],
    ),
  );

  static pw.Widget _pdfInfo(String label, String value) => pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 8),
    child: pw.RichText(
      text: pw.TextSpan(
        children: [
          pw.TextSpan(
            text: '$label: ',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.TextSpan(text: value),
        ],
      ),
    ),
  );

  static Future<Uint8List> _normalizeSignatureForPdf(Uint8List bytes) async {
    try {
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final image = frame.image;

      // Mantém assinatura em formato mais largo para caber melhor nos campos do PDF.
      if (image.width >= image.height) return bytes;

      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.translate(image.height.toDouble(), 0);
      canvas.rotate(math.pi / 2);
      canvas.drawImage(image, Offset.zero, Paint());

      final picture = recorder.endRecording();
      final rotated = await picture.toImage(image.height, image.width);
      final data = await rotated.toByteData(format: ui.ImageByteFormat.png);
      return data?.buffer.asUint8List() ?? bytes;
    } catch (_) {
      return bytes;
    }
  }

  static Future<pw.MemoryImage?> _tryLoadMemoryImage(String assetPath) async {
    try {
      final data = await rootBundle.load(assetPath);
      final bytes = data.buffer.asUint8List();
      if (bytes.isEmpty) return null;
      return pw.MemoryImage(bytes);
    } catch (_) {
      return null;
    }
  }

  static Future<pw.MemoryImage?> _loadCardTemplateFromHtml() async {
    return _cachedCardTemplateFromHtml;
  }

  static Future<File?> buildAndSaveCardDocx({
    required CertificateRecord record,
  }) async {
    return null;
  }

  static Future<Uint8List?> _buildCardDocxBytes({
    required CertificateRecord record,
  }) async {
    return null;
  }

  static String _cityDateForCardWord(String dataDocumento) {
    final parsed = _parseDocumentDate(dataDocumento);
    final date = parsed ?? DateTime.now();
    return 'Belo Horizonte, ${_fmt.format(date)}';
  }
}

class _CertSignatureCaptureTile extends StatelessWidget {
  const _CertSignatureCaptureTile({
    required this.label,
    required this.accent,
    required this.tonal,
    required this.bytes,
    required this.onTap,
    this.onClear,
  });

  final String label;
  final Color accent;
  final Color tonal;
  final Uint8List? bytes;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: accent.withValues(alpha: 0.9),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        RepaintBoundary(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            height: 160,
            decoration: BoxDecoration(
              color: const Color(0xFFF8FBFD),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: bytes == null ? const Color(0xFFD7E0E8) : accent,
                width: bytes == null ? 1 : 1.4,
              ),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: bytes == null
                  ? const Center(
                      key: ValueKey('cert-sig-empty'),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.draw_outlined,
                            size: 28,
                            color: Color(0xFF6A7B85),
                          ),
                          SizedBox(height: 8),
                          Text('Toque no botão para assinar'),
                        ],
                      ),
                    )
                  : ClipRRect(
                      key: const ValueKey('cert-sig-filled'),
                      borderRadius: BorderRadius.circular(18),
                      child: Image.memory(
                        bytes!,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.medium,
                        gaplessPlayback: true,
                      ),
                    ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: onTap,
                icon: Icon(
                  bytes == null ? Icons.draw_outlined : Icons.edit_outlined,
                ),
                label: Text(
                  bytes == null
                      ? 'Abrir tela de assinatura'
                      : 'Refazer assinatura',
                ),
                style: FilledButton.styleFrom(
                  foregroundColor: accent,
                  backgroundColor: tonal.withValues(alpha: 0.65),
                ),
              ),
            ),
            if (bytes != null && onClear != null) ...[
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: onClear,
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('Apagar'),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class HomeCard extends StatelessWidget {
  const HomeCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon, size: 32, color: color),
              ),
              const SizedBox(height: 24),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: AppBrand.black,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          subtitle,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: const Color(0xFF49606B),
                                height: 1.35,
                              ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F5F8),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.arrow_forward_rounded),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.title,
    required this.child,
    this.titleColor,
  });
  final String title;
  final Widget child;

  /// Se definido, usa a cor da marca no título (ex.: certificado vermelho).
  final Color? titleColor;
  @override
  Widget build(BuildContext context) {
    final accent = titleColor ?? AppBrand.black;
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: titleColor != null
            ? BorderSide(color: titleColor!.withValues(alpha: 0.22), width: 1)
            : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: accent,
              ),
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

class InfoRow extends StatelessWidget {
  const InfoRow({super.key, required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: RichText(
        text: TextSpan(
          style: DefaultTextStyle.of(context).style.copyWith(height: 1.4),
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}

String? requiredField(String? value) {
  if (value == null || value.trim().isEmpty) return 'Campo obrigatório';
  return null;
}
