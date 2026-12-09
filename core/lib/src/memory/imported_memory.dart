enum ActivityOrigin { captured, imported }

const piecesImportSource = 'pieces';
const piecesActivitySourcePrefix = 'pieces:';
const piecesEpisodeSourcePrefix = 'pieces:summary:';
const erasedImportedDocumentBody = '{}';

bool isImportedEpisodeKey(String sourceKey) =>
    sourceKey.startsWith(piecesEpisodeSourcePrefix);
