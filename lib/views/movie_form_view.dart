import 'package:flutter/material.dart';

import '../models/movie.dart';

/// View (MVVM): form per creare o modificare un film.
/// Restituisce il Movie compilato con Navigator.pop; il salvataggio
/// lo fa il ViewModel.
class MovieFormView extends StatefulWidget {
  const MovieFormView({super.key, this.movie});

  final Movie? movie;

  @override
  State<MovieFormView> createState() => _MovieFormViewState();
}

class _MovieFormViewState extends State<MovieFormView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _duration;
  late final TextEditingController _plot;
  late final TextEditingController _year;

  bool get _isEdit => widget.movie != null;

  @override
  void initState() {
    super.initState();
    final m = widget.movie;
    _title = TextEditingController(text: m?.title ?? '');
    _duration = TextEditingController(text: m?.duration.toString() ?? '');
    _plot = TextEditingController(text: m?.plot ?? '');
    _year = TextEditingController(text: m?.year.toString() ?? '');
  }

  @override
  void dispose() {
    _title.dispose();
    _duration.dispose();
    _plot.dispose();
    _year.dispose();
    super.dispose();
  }

  String? _required(String? v) => (v == null || v.trim().isEmpty) ? 'Campo obbligatorio' : null;

  String? _positiveInt(String? v) {
    final n = int.tryParse(v?.trim() ?? '');
    return (n == null || n <= 0) ? 'Inserisci un numero intero positivo' : null;
  }

  String? _validYear(String? v) {
    final n = int.tryParse(v?.trim() ?? '');
    final max = DateTime.now().year + 5;
    return (n == null || n < 1888 || n > max) ? 'Anno tra 1888 e $max' : null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Movie(
        id: widget.movie?.id,
        title: _title.text.trim(),
        duration: int.parse(_duration.text.trim()),
        plot: _plot.text.trim(),
        year: int.parse(_year.text.trim()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Modifica film' : 'Nuovo film')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Titolo'),
              textInputAction: TextInputAction.next,
              validator: _required,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _year,
                    decoration: const InputDecoration(labelText: 'Anno'),
                    keyboardType: TextInputType.number,
                    validator: _validYear,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _duration,
                    decoration: const InputDecoration(labelText: 'Durata (min)'),
                    keyboardType: TextInputType.number,
                    validator: _positiveInt,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _plot,
              decoration: const InputDecoration(labelText: 'Trama', alignLabelWithHint: true),
              minLines: 3,
              maxLines: 6,
              validator: _required,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: Text(_isEdit ? 'Salva modifiche' : 'Aggiungi'),
            ),
          ],
        ),
      ),
    );
  }
}
