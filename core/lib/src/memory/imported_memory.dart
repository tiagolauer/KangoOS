const piecesImportSource = 'pieces';
const piecesActivitySourcePrefix = 'pieces:';
const piecesEpisodeSourcePrefix = 'pieces:summary:';
const erasedImportedDocumentBody = '{}';

bool isImportedActivitySource(String? sourceId) =>
    sourceId != null && sourceId.startsWith(piecesActivitySourcePrefix);

bool isImportedEpisodeKey(String sourceKey) =>
    sourceKey.startsWith(piecesEpisodeSourcePrefix);
