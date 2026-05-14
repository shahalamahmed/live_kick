const { Pool } = require('pg');

class PostgresStreamRepository {
  constructor(connectionString) {
    this.pool = new Pool({ connectionString });
  }

  async listByMatchId(matchId) {
    const result = await this.pool.query(
      `select
        id,
        match_id as "matchId",
        label,
        url,
        type,
        quality,
        referer,
        user_agent as "userAgent",
        is_available as "isAvailable",
        priority
      from stream_sources
      where match_id = $1
      order by priority asc, created_at asc`,
      [matchId]
    );
    return result.rows;
  }

  async create(matchId, input) {
    const result = await this.pool.query(
      `insert into stream_sources (
        match_id, label, url, type, quality, referer, user_agent, is_available, priority
      ) values ($1,$2,$3,$4,$5,$6,$7,$8,$9)
      returning
        id,
        match_id as "matchId",
        label,
        url,
        type,
        quality,
        referer,
        user_agent as "userAgent",
        is_available as "isAvailable",
        priority`,
      [
        matchId,
        input.label,
        input.url,
        input.type,
        input.quality,
        input.referer ?? null,
        input.userAgent ?? null,
        input.isAvailable ?? true,
        input.priority ?? 1
      ]
    );
    return result.rows[0];
  }

  async update(streamId, input) {
    const fields = [];
    const values = [];
    let position = 1;
    const mapping = {
      label: 'label',
      url: 'url',
      type: 'type',
      quality: 'quality',
      referer: 'referer',
      userAgent: 'user_agent',
      isAvailable: 'is_available',
      priority: 'priority'
    };
    for (const [key, column] of Object.entries(mapping)) {
      if (Object.prototype.hasOwnProperty.call(input, key)) {
        fields.push(`${column} = $${position}`);
        values.push(input[key]);
        position += 1;
      }
    }
    if (fields.length === 0) {
      const result = await this.pool.query(
        `select
          id,
          match_id as "matchId",
          label,
          url,
          type,
          quality,
          referer,
          user_agent as "userAgent",
          is_available as "isAvailable",
          priority
        from stream_sources
        where id = $1`,
        [streamId]
      );
      return result.rows[0] ?? null;
    }
    values.push(streamId);
    const result = await this.pool.query(
      `update stream_sources
      set ${fields.join(', ')}
      where id = $${position}
      returning
        id,
        match_id as "matchId",
        label,
        url,
        type,
        quality,
        referer,
        user_agent as "userAgent",
        is_available as "isAvailable",
        priority`,
      values
    );
    return result.rows[0] ?? null;
  }

  async remove(streamId) {
    const result = await this.pool.query(
      'delete from stream_sources where id = $1',
      [streamId]
    );
    return result.rowCount > 0;
  }

  async dispose() {
    await this.pool.end();
  }
}

module.exports = { PostgresStreamRepository };
