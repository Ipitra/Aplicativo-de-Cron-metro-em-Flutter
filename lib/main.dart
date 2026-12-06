import 'dart:async';
import 'package:flutter/material.dart';

// Ponto de entrada do aplicativo.
void main() {
  runApp(const CronometroApp());
}

/// Widget raiz do aplicativo. Apenas configura o MaterialApp
/// e define a tela do cronômetro como home.
class CronometroApp extends StatelessWidget {
  const CronometroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cronômetro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const TelaCronometro(),
    );
  }
}

/// Tela principal do cronômetro.
/// É um StatefulWidget pois precisa manter e atualizar o estado
/// (tempo decorrido, se está rodando ou pausado, etc).
class TelaCronometro extends StatefulWidget {
  const TelaCronometro({super.key});

  @override
  State<TelaCronometro> createState() => _TelaCronometroState();
}

class _TelaCronometroState extends State<TelaCronometro> {
  // Duração total já contada pelo cronômetro.
  Duration _tempoDecorrido = Duration.zero;

  // Timer responsável por disparar um callback a cada 1 segundo.
  Timer? _timer;

  // Indica se o cronômetro está em execução (contando o tempo).
  bool _emExecucao = false;

  // Indica se o cronômetro já foi iniciado alguma vez (para diferenciar
  // o estado "Iniciar" do estado "Continuar" após uma pausa).
  bool _jaIniciado = false;

  /// Inicia (ou retoma) a contagem do tempo.
  /// Cria um Timer periódico de 1 segundo que incrementa o tempo
  /// decorrido e atualiza a interface via setState.
  void _iniciarCronometro() {
    // Evita criar múltiplos Timers caso o botão seja pressionado
    // mais de uma vez enquanto já está em execução.
    if (_emExecucao) return;

    setState(() {
      _emExecucao = true;
      _jaIniciado = true;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _tempoDecorrido += const Duration(seconds: 1);
      });
    });
  }

  /// Pausa o cronômetro, cancelando o Timer mas mantendo
  /// o tempo decorrido salvo em _tempoDecorrido.
  void _pausarCronometro() {
    _timer?.cancel();
    setState(() {
      _emExecucao = false;
    });
  }

  /// Zera o cronômetro: cancela o Timer (se houver) e
  /// reseta o tempo decorrido e os estados de controle.
  void _zerarCronometro() {
    _timer?.cancel();
    setState(() {
      _tempoDecorrido = Duration.zero;
      _emExecucao = false;
      _jaIniciado = false;
    });
  }

  /// Formata a Duration para o padrão MM:SS.
  String _formatarTempo(Duration duracao) {
    final minutos = duracao.inMinutes.remainder(60).toString().padLeft(2, '0');
    final segundos = duracao.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutos:$segundos';
  }

  @override
  void dispose() {
    // Importante cancelar o Timer ao destruir o widget,
    // evitando vazamento de memória e chamadas de setState
    // em um widget já desmontado.
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CRONÔMETRO'),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Exibição do tempo formatado no centro da tela.
            Text(
              _formatarTempo(_tempoDecorrido),
              style: const TextStyle(
                fontSize: 64,
                fontWeight: FontWeight.bold,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 48),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Botão principal: alterna entre "Iniciar", "Pausar"
                // e "Continuar" conforme o estado atual.
                ElevatedButton(
                  onPressed: _emExecucao ? _pausarCronometro : _iniciarCronometro,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                  ),
                  child: Text(_textoBotaoPrincipal()),
                ),
                const SizedBox(width: 24),
                // Botão de zerar, disponível em qualquer estado.
                ElevatedButton(
                  onPressed: _zerarCronometro,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Zerar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Retorna o texto correto do botão principal de acordo
  /// com o estado atual do cronômetro:
  /// - "Iniciar" se nunca foi iniciado.
  /// - "Pausar" se está em execução.
  /// - "Continuar" se foi pausado após já ter iniciado.
  String _textoBotaoPrincipal() {
    if (_emExecucao) {
      return 'Pausar';
    } else if (_jaIniciado) {
      return 'Continuar';
    } else {
      return 'Iniciar';
    }
  }
}
