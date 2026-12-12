import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/network/api_client.dart';
import '../domain/agent_desk.dart';

class HttpAgentDeskRepository implements AgentDeskRepository {
  HttpAgentDeskRepository(this._api);
  final ApiClient _api;

  @override
  Future<AgentDesk> desk() async => AgentDesk.fromJson(await _api.get('/agents/desk'));
}

final agentDeskRepositoryProvider = Provider<AgentDeskRepository>((ref) => HttpAgentDeskRepository(ref.watch(apiClientProvider)));

/// Refreshed every few seconds by the home card while it is on screen.
final agentDeskProvider = FutureProvider.autoDispose<AgentDesk>((ref) => ref.watch(agentDeskRepositoryProvider).desk());
