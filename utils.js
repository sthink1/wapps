// File: utils.js
const logger = require('./logger');
const { pool } = require('./dbConnection');

// ────────────────────────────────────────────────
// NYSE Holidays 2020–2036 (from etfHolidays.html)
// Used for adjusting dates to prior trading days in ETF compare
const HOLIDAYS_2020_2036 = [
  [2020, 1, 1], [2020, 1, 20], [2020, 2, 17], [2020, 4, 10], [2020, 5, 25], [2020, 7, 3], [2020, 9, 7], [2020, 11, 26], [2020, 12, 25],
  [2021, 1, 1], [2021, 1, 18], [2021, 2, 15], [2021, 4, 2], [2021, 5, 31], [2021, 6, 18], [2021, 7, 5], [2021, 9, 6], [2021, 11, 25], [2021, 12, 24],
  [2022, 1, 17], [2022, 2, 21], [2022, 4, 15], [2022, 5, 30], [2022, 6, 20], [2022, 7, 4], [2022, 9, 5], [2022, 11, 24], [2022, 12, 26],
  [2023, 1, 2], [2023, 1, 16], [2023, 2, 20], [2023, 4, 7], [2023, 5, 29], [2023, 6, 19], [2023, 7, 4], [2023, 9, 4], [2023, 11, 23], [2023, 12, 25],
  [2024, 1, 1], [2024, 1, 15], [2024, 2, 19], [2024, 3, 29], [2024, 5, 27], [2024, 6, 19], [2024, 7, 4], [2024, 9, 2], [2024, 11, 28], [2024, 12, 25],
  [2025, 1, 1], [2025, 1, 20], [2025, 2, 17], [2025, 4, 18], [2025, 5, 26], [2025, 6, 19], [2025, 7, 4], [2025, 9, 1], [2025, 11, 27], [2025, 12, 25],
  [2026, 1, 1], [2026, 1, 19], [2026, 2, 16], [2026, 4, 3], [2026, 5, 25], [2026, 6, 19], [2026, 7, 3], [2026, 9, 7], [2026, 11, 26], [2026, 12, 25],
  [2027, 1, 1], [2027, 1, 18], [2027, 2, 15], [2027, 3, 26], [2027, 5, 31], [2027, 6, 18], [2027, 7, 5], [2027, 9, 6], [2027, 11, 25], [2027, 12, 24],
  [2028, 1, 17], [2028, 2, 21], [2028, 4, 14], [2028, 5, 29], [2028, 6, 19], [2028, 7, 4], [2028, 9, 4], [2028, 11, 23], [2028, 12, 25],
  [2029, 1, 1], [2029, 1, 15], [2029, 2, 19], [2029, 3, 30], [2029, 5, 28], [2029, 6, 19], [2029, 7, 4], [2029, 9, 3], [2029, 11, 22], [2029, 12, 25],
  [2030, 1, 1], [2030, 1, 21], [2030, 2, 18], [2030, 4, 19], [2030, 5, 27], [2030, 6, 19], [2030, 7, 4], [2030, 9, 2], [2030, 11, 28], [2030, 12, 25],
  [2031, 1, 1], [2031, 1, 20], [2031, 2, 17], [2031, 4, 11], [2031, 5, 26], [2031, 6, 19], [2031, 7, 4], [2031, 9, 1], [2031, 11, 27], [2031, 12, 25],
  [2032, 1, 1], [2032, 1, 19], [2032, 2, 16], [2032, 3, 26], [2032, 5, 31], [2032, 6, 18], [2032, 7, 5], [2032, 9, 6], [2032, 11, 25], [2032, 12, 24],
  [2033, 1, 17], [2033, 2, 21], [2033, 4, 15], [2033, 5, 30], [2033, 6, 20], [2033, 7, 4], [2033, 9, 5], [2033, 11, 24], [2033, 12, 26],
  [2034, 1, 2], [2034, 1, 16], [2034, 2, 20], [2034, 4, 7], [2034, 5, 29], [2034, 6, 19], [2034, 7, 4], [2034, 9, 4], [2034, 11, 23], [2034, 12, 25],
  [2035, 1, 1], [2035, 1, 15], [2035, 2, 19], [2035, 3, 23], [2035, 5, 28], [2035, 6, 19], [2035, 7, 4], [2035, 9, 3], [2035, 11, 22], [2035, 12, 25],
  [2036, 1, 1], [2036, 1, 21], [2036, 2, 18], [2036, 4, 11], [2036, 5, 26], [2036, 6, 19], [2036, 7, 4], [2036, 9, 1], [2036, 11, 27], [2036, 12, 25]
];

const holidays = HOLIDAYS_2020_2036.map(([y, m, d]) => new Date(y, m - 1, d));

function handleDbError(error, res, customMessage = 'Database error') {
    logger.error('Database operation failed (details omitted)');
    if (error.code === 'ER_DUP_ENTRY') {
        return res.status(400).json({ error: 'Duplicate entry(be)' });
    }
    res.status(500).json({ error: customMessage });
}

async function withTransaction(callback) {
    const connection = await pool.getConnection();
    try {
        await connection.beginTransaction();
        const result = await callback(connection);
        await connection.commit();
        return result;
    } catch (err) {
        await connection.rollback();
        throw err;
    } finally {
        connection.release();
    }
}

// Only explicitly selected, database-only callbacks may use this helper.
// Retry a fresh transaction after a confirmed rollback of a MariaDB snapshot conflict.
async function withSnapshotRetryTransaction(callback) {
    const maxAttempts = 4;
    for (let attempt = 1; attempt <= maxAttempts; attempt++) {
        const connection = await pool.getConnection();
        let phase = 'begin';
        let discard = false;
        try {
            await connection.beginTransaction();
            phase = 'callback';
            const result = await callback(connection);
            phase = 'commit';
            await connection.commit();
            return result;
        } catch (error) {
            try {
                await connection.rollback();
            } catch (rollbackError) {
                // Do not reuse a connection or replay an uncertain transaction.
                discard = true;
                throw rollbackError;
            }
            if (phase !== 'callback' || error?.code !== 'ER_CHECKREAD' ||
                attempt === maxAttempts) {
                throw error;
            }
        } finally {
            if (discard) connection.destroy();
            else connection.release();
        }

        // No connection is held during bounded exponential backoff with jitter.
        logger.info('Database snapshot conflict rolled back; retrying transaction');
        const delay = 25 * (2 ** (attempt - 1)) + Math.floor(Math.random() * 50);
        await new Promise(resolve => setTimeout(resolve, delay));
    }
}

module.exports = {
    handleDbError,
    withTransaction,
    withSnapshotRetryTransaction,
    holidays          // ← export the Date objects array
};