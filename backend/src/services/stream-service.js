class StreamService {
  constructor(repository) {
    this.repository = repository;
  }

  async listByMatchId(matchId) {
    return this.repository.listByMatchId(matchId);
  }

  async create(matchId, input) {
    return this.repository.create(matchId, input);
  }

  async update(streamId, input) {
    return this.repository.update(streamId, input);
  }

  async remove(streamId) {
    return this.repository.remove(streamId);
  }
}

module.exports = { StreamService };
