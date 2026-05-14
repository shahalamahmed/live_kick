import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/config/admin_prefs.dart';
import '../../../core/config/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/match.dart';
import '../../../domain/entities/stream_link.dart';
import '../../../domain/entities/stream_type.dart';
import '../../../shared/widgets/widgets.dart';
import '../providers/admin_providers.dart';

class AdminScreen extends ConsumerStatefulWidget {
  const AdminScreen({super.key});

  @override
  ConsumerState<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends ConsumerState<AdminScreen> {
  late final TextEditingController _tokenController;
  bool _didLoadSavedToken = false;
  bool _syncingFixtures = false;
  bool _syncingStandings = false;

  @override
  void initState() {
    super.initState();
    _tokenController = TextEditingController();
  }

  @override
  void dispose() {
    _tokenController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<String> savedTokenAsync = ref.watch(savedAdminTokenProvider);
    final DateTime selectedDate = ref.watch(adminSelectedDateProvider);
    final AsyncValue<List<Match>> matchesAsync = ref.watch(adminMatchesProvider);
    final List<MapEntry<String, String>> leagueOptions = ref.watch(adminLeagueOptionsProvider);
    final String selectedLeague = ref.watch(adminSyncLeagueProvider);

    if (!_didLoadSavedToken) {
      savedTokenAsync.whenData((String value) {
        if (!_didLoadSavedToken && value.isNotEmpty) {
          _tokenController.text = value;
          ref.read(adminTokenProvider.notifier).state = value;
        }
        _didLoadSavedToken = true;
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: <Widget>[
          _SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'Admin Token',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _tokenController,
                  obscureText: true,
                  onChanged: (String value) => ref.read(adminTokenProvider.notifier).state = value.trim(),
                  decoration: const InputDecoration(
                    hintText: 'Enter admin token',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () async {
                      final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
                      final SharedPreferences prefs = await ref.read(sharedPreferencesProvider.future);
                      await prefs.setString(AdminPrefs.adminTokenKey, _tokenController.text.trim());
                      if (!mounted) {
                        return;
                      }
                      messenger.showSnackBar(
                        const SnackBar(content: Text('Admin token saved')),
                      );
                    },
                    child: const Text('Save Token'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _SectionCard(
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text(
                        'Match Date',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _dateLabel(selectedDate),
                        style: const TextStyle(color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final DateTime now = DateTime.now();
                    final DateTime? date = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: now.subtract(const Duration(days: 365)),
                      lastDate: now.add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      ref.read(adminSelectedDateProvider.notifier).state = date;
                    }
                  },
                  child: const Text('Change'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'Backend Sync',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _syncingFixtures
                            ? null
                            : () async {
                                final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
                                final String adminToken = ref.read(adminTokenProvider);
                                if (adminToken.isEmpty) {
                                  messenger.showSnackBar(
                                    const SnackBar(content: Text('Admin token lagbe')),
                                  );
                                  return;
                                }
                                setState(() {
                                  _syncingFixtures = true;
                                });
                                try {
                                  final Map<String, dynamic> result = await ref.read(adminApiClientProvider).syncFixtures(
                                        adminToken: adminToken,
                                        date: selectedDate,
                                      );
                                  ref.invalidate(adminMatchesProvider);
                                  if (mounted) {
                                    messenger.showSnackBar(
                                      SnackBar(content: Text('Fixtures synced: ${result['count'] ?? 0}')),
                                    );
                                  }
                                } catch (_) {
                                  if (mounted) {
                                    messenger.showSnackBar(
                                      const SnackBar(content: Text('Fixtures sync failed')),
                                    );
                                  }
                                } finally {
                                  if (mounted) {
                                    setState(() {
                                      _syncingFixtures = false;
                                    });
                                  }
                                }
                              },
                        child: Text(_syncingFixtures ? 'Syncing...' : 'Sync Fixtures'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: selectedLeague,
                        dropdownColor: AppTheme.surface,
                        decoration: const InputDecoration(
                          labelText: 'Standings League',
                          border: OutlineInputBorder(),
                        ),
                        items: leagueOptions
                            .map(
                              (MapEntry<String, String> entry) => DropdownMenuItem<String>(
                                value: entry.value,
                                child: Text(entry.key),
                              ),
                            )
                            .toList(),
                        onChanged: (String? value) {
                          if (value != null) {
                            ref.read(adminSyncLeagueProvider.notifier).state = value;
                            ref.invalidate(adminStandingsPreviewProvider);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _syncingStandings
                        ? null
                        : () async {
                            final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
                            final String adminToken = ref.read(adminTokenProvider);
                            if (adminToken.isEmpty) {
                              messenger.showSnackBar(
                                const SnackBar(content: Text('Admin token lagbe')),
                              );
                              return;
                            }
                            setState(() {
                              _syncingStandings = true;
                            });
                            try {
                              final Map<String, dynamic> result = await ref.read(adminApiClientProvider).syncStandings(
                                    adminToken: adminToken,
                                    leagueId: ref.read(adminSyncLeagueProvider),
                                    season: AppConstants.currentSeason,
                                  );
                              ref.invalidate(adminStandingsPreviewProvider);
                              if (mounted) {
                                messenger.showSnackBar(
                                  SnackBar(content: Text('Standings synced: ${result['count'] ?? 0}')),
                                );
                              }
                            } catch (_) {
                              if (mounted) {
                                messenger.showSnackBar(
                                  const SnackBar(content: Text('Standings sync failed')),
                                );
                              }
                            } finally {
                              if (mounted) {
                                setState(() {
                                  _syncingStandings = false;
                                });
                              }
                            }
                          },
                    child: Text(_syncingStandings ? 'Syncing...' : 'Sync Standings'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Matches',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          matchesAsync.when(
            loading: () => Column(
              children: List<Widget>.generate(3, (int index) => const ShimmerMatchCard()),
            ),
            error: (Object error, StackTrace stackTrace) => ApiErrorWidget(
              message: 'Could not load matches',
              onRetry: () => ref.invalidate(adminMatchesProvider),
            ),
            data: (List<Match> matches) {
              if (matches.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      'No matches found for this date',
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                  ),
                );
              }
              return Column(
                children: matches
                    .map(
                      (Match match) => _AdminMatchCard(
                        match: match,
                        onManage: () => _openManageStreams(match),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _openManageStreams(Match match) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      builder: (BuildContext context) {
        return _ManageStreamsSheet(match: match);
      },
    );
  }

  String _dateLabel(DateTime date) {
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}

class _AdminMatchCard extends StatelessWidget {
  const _AdminMatchCard({
    required this.match,
    required this.onManage,
  });

  final Match match;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border, width: 0.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              match.league,
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 8),
            Text(
              '${match.homeTeam} vs ${match.awayTeam}',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              match.id,
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton(
                onPressed: onManage,
                child: const Text('Manage Streams'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ManageStreamsSheet extends ConsumerStatefulWidget {
  const _ManageStreamsSheet({required this.match});

  final Match match;

  @override
  ConsumerState<_ManageStreamsSheet> createState() => _ManageStreamsSheetState();
}

class _ManageStreamsSheetState extends ConsumerState<_ManageStreamsSheet> {
  late final TextEditingController _labelController;
  late final TextEditingController _urlController;
  late final TextEditingController _qualityController;
  late final TextEditingController _priorityController;
  late final TextEditingController _refererController;
  late final TextEditingController _userAgentController;
  StreamType _selectedType = StreamType.m3u8;
  bool _isSubmitting = false;
  bool _isAvailable = true;
  String? _errorMessage;
  StreamLink? _editingStream;

  @override
  void initState() {
    super.initState();
    _labelController = TextEditingController();
    _urlController = TextEditingController();
    _qualityController = TextEditingController(text: 'HD');
    _priorityController = TextEditingController(text: '1');
    _refererController = TextEditingController();
    _userAgentController = TextEditingController();
  }

  @override
  void dispose() {
    _labelController.dispose();
    _urlController.dispose();
    _qualityController.dispose();
    _priorityController.dispose();
    _refererController.dispose();
    _userAgentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String adminToken = ref.watch(adminTokenProvider);
    final AsyncValue<List<StreamLink>> streamsAsync = ref.watch(adminStreamsProvider(widget.match.id));
    final EdgeInsets viewInsets = MediaQuery.of(context).viewInsets;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, viewInsets.bottom + 16),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              '${widget.match.homeTeam} vs ${widget.match.awayTeam}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            const Text(
              'Existing Streams',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            streamsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: CircularProgressIndicator(color: AppTheme.primary),
              ),
              error: (Object error, StackTrace stackTrace) => const Text(
                'Could not load streams',
                style: TextStyle(color: AppTheme.textSecondary),
              ),
              data: (List<StreamLink> streams) {
                if (streams.isEmpty) {
                  return const Text(
                    'No streams added yet',
                    style: TextStyle(color: AppTheme.textSecondary),
                  );
                }
                return Column(
                  children: streams.map((StreamLink stream) => _buildStreamItem(stream, adminToken)).toList(),
                );
              },
            ),
            const SizedBox(height: 16),
            Text(
              _editingStream == null ? 'Add Stream' : 'Edit Stream',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _labelController,
              decoration: const InputDecoration(
                labelText: 'Label',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _urlController,
              decoration: const InputDecoration(
                labelText: 'URL',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: DropdownButtonFormField<StreamType>(
                    initialValue: _selectedType,
                    dropdownColor: AppTheme.surface,
                    decoration: const InputDecoration(
                      labelText: 'Type',
                      border: OutlineInputBorder(),
                    ),
                    items: StreamType.values
                        .map(
                          (StreamType value) => DropdownMenuItem<StreamType>(
                            value: value,
                            child: Text(value == StreamType.m3u8 ? 'M3U8' : 'Embed'),
                          ),
                        )
                        .toList(),
                    onChanged: (StreamType? value) {
                      if (value != null) {
                        setState(() {
                          _selectedType = value;
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _qualityController,
                    decoration: const InputDecoration(
                      labelText: 'Quality',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _priorityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Priority',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _refererController,
              decoration: const InputDecoration(
                labelText: 'Referer',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _userAgentController,
              decoration: const InputDecoration(
                labelText: 'User Agent',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _isAvailable,
              onChanged: (bool value) {
                setState(() {
                  _isAvailable = value;
                });
              },
              title: const Text('Available'),
            ),
            if (_errorMessage != null) ...<Widget>[
              const SizedBox(height: 10),
              Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.redAccent),
              ),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSubmitting
                    ? null
                    : () async {
                        if (adminToken.isEmpty) {
                          setState(() {
                            _errorMessage = 'Admin token lagbe';
                          });
                          return;
                        }
                        final int priority = int.tryParse(_priorityController.text.trim()) ?? 1;
                        final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
                        final bool isEditing = _editingStream != null;
                        setState(() {
                          _isSubmitting = true;
                          _errorMessage = null;
                        });
                        try {
                          if (isEditing) {
                            await ref.read(adminApiClientProvider).updateStream(
                                  adminToken: adminToken,
                                  streamId: _editingStream!.id,
                                  label: _labelController.text.trim(),
                                  url: _urlController.text.trim(),
                                  type: _selectedType,
                                  quality: _qualityController.text.trim(),
                                  priority: priority,
                                  referer: _refererController.text.trim().isEmpty ? null : _refererController.text.trim(),
                                  userAgent: _userAgentController.text.trim().isEmpty ? null : _userAgentController.text.trim(),
                                  isAvailable: _isAvailable,
                                );
                          } else {
                            await ref.read(adminApiClientProvider).createStream(
                                  adminToken: adminToken,
                                  matchId: widget.match.id,
                                  label: _labelController.text.trim(),
                                  url: _urlController.text.trim(),
                                  type: _selectedType,
                                  quality: _qualityController.text.trim(),
                                  priority: priority,
                                  referer: _refererController.text.trim().isEmpty ? null : _refererController.text.trim(),
                                  userAgent: _userAgentController.text.trim().isEmpty ? null : _userAgentController.text.trim(),
                                );
                          }
                          ref.invalidate(adminStreamsProvider(widget.match.id));
                          _clearForm();
                          _editingStream = null;
                          if (mounted) {
                            messenger.showSnackBar(
                              SnackBar(content: Text(isEditing ? 'Stream updated' : 'Stream added')),
                            );
                          }
                        } catch (_) {
                          setState(() {
                            _errorMessage = isEditing ? 'Stream update kora jai nai' : 'Stream add kora jai nai';
                          });
                        } finally {
                          if (mounted) {
                            setState(() {
                              _isSubmitting = false;
                            });
                          }
                        }
                      },
                child: Text(_isSubmitting ? 'Saving...' : _editingStream == null ? 'Add Stream' : 'Update Stream'),
              ),
            ),
            if (_editingStream != null) ...<Widget>[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _editingStream = null;
                      _clearForm();
                      _errorMessage = null;
                    });
                  },
                  child: const Text('Cancel Edit'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStreamItem(StreamLink stream, String adminToken) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceAlt,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(stream.label, style: const TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(
                      '${stream.type.name.toUpperCase()} | ${stream.quality}',
                      style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Icon(
                stream.isAvailable ? Icons.check_circle_rounded : Icons.cancel_rounded,
                color: stream.isAvailable ? Colors.green : Colors.red,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _editingStream = stream;
                      _labelController.text = stream.label;
                      _urlController.text = stream.url;
                      _qualityController.text = stream.quality;
                      _priorityController.text = '1';
                      _refererController.text = stream.referer ?? '';
                      _userAgentController.text = stream.userAgent ?? '';
                      _selectedType = stream.type;
                      _isAvailable = stream.isAvailable;
                      _errorMessage = null;
                    });
                  },
                  child: const Text('Edit'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    if (adminToken.isEmpty) {
                      setState(() {
                        _errorMessage = 'Admin token lagbe';
                      });
                      return;
                    }
                    try {
                      await ref.read(adminApiClientProvider).deleteStream(
                            adminToken: adminToken,
                            streamId: stream.id,
                          );
                      ref.invalidate(adminStreamsProvider(widget.match.id));
                      if (_editingStream?.id == stream.id) {
                        setState(() {
                          _editingStream = null;
                          _clearForm();
                        });
                      }
                    } catch (_) {
                      setState(() {
                        _errorMessage = 'Stream delete kora jai nai';
                      });
                    }
                  },
                  child: const Text('Delete'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _clearForm() {
    _labelController.clear();
    _urlController.clear();
    _qualityController.text = 'HD';
    _priorityController.text = '1';
    _refererController.clear();
    _userAgentController.clear();
    _selectedType = StreamType.m3u8;
    _isAvailable = true;
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border, width: 0.5),
      ),
      child: child,
    );
  }
}
