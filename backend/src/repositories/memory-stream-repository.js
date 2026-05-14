const { defaultStreams } = require('../data/default-streams');

class MemoryStreamRepository {
  constructor(initialData) {
    this.store = new Map();
    for (const [matchId, streams] of Object.entries(initialData ?? {})) {
      this.store.set(matchId, streams.map((stream) => ({ ...stream })));
    }
  }

  async listByMatchId(matchId) {
    const streams = this.store.get(matchId);
    if (streams && streams.length > 0) {
      return [...streams].sort((a, b) => a.priority - b.priority);
    }
    return defaultStreams.map((stream, index) => ({
      ...stream,
      id: `${matchId}-${index + 1}`
    }));
  }

  async create(matchId, input) {
    const current = this.store.get(matchId) ?? [];
    const item = {
      id: `${matchId}-${Date.now()}`,
      matchId,
      label: input.label,
      url: input.url,
      type: input.type,
      quality: input.quality,
      referer: input.referer ?? null,
      userAgent: input.userAgent ?? null,
      isAvailable: input.isAvailable ?? true,
      priority: input.priority ?? current.length + 1
    };
    current.push(item);
    this.store.set(matchId, current);
    return item;
  }

  async update(streamId, input) {
    for (const [matchId, streams] of this.store.entries()) {
      const index = streams.findIndex((stream) => stream.id === streamId);
      if (index >= 0) {
        streams[index] = { ...streams[index], ...input };
        this.store.set(matchId, streams);
        return streams[index];
      }
    }
    return null;
  }

  async remove(streamId) {
    for (const [matchId, streams] of this.store.entries()) {
      const nextStreams = streams.filter((stream) => stream.id !== streamId);
      if (nextStreams.length != streams.length) {
        this.store.set(matchId, nextStreams);
        return true;
      }
    }
    return false;
  }
}

module.exports = { MemoryStreamRepository };
