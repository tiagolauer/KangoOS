const piecesImportSource = 'pieces';
const piecesActivitySourcePrefix = 'pieces:';
const piecesEpisodeSourcePrefix = 'pieces:summary:';

bool isImportedActivitySource(String? sourceId) =>
    sourceId != null && sourceId.startsWith(piecesActivitySourcePrefix);

bool isImportedEpisodeKey(String sourceKey) =>
    sourceKey.startsWith(piecesEpisodeSourcePrefix);
