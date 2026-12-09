import { relationalStore as rs } from '@kit.ArkData';
import { Student } from '../model/Student';

export class RDB {
  private readonly _db: Promise<rs.RdbStore>;

  constructor(context: Context) {
    this._db = this._initRdb(context).catch((err: BusinessError) => {
      console.error(`Get RDB failed: ${err.code}, ${err.message}`)
      throw new Error(err.message);
    })
  }

  /**
   * Initialize RDB.
   *
   * @param context - The application context.
   * @throws { BusinessError }
   * @returns A rs.RdbStore instance.
   */
  private async _initRdb(context: Context): Promise<rs.RdbStore> {
    const DB_CONFIG: rs.StoreConfig = {
      name: 'main.db',
      securityLevel: rs.SecurityLevel.S1
    };

    const _database = await rs.getRdbStore(context, DB_CONFIG);
    if (_database.version === 0) {
      _database.executeSync('CREATE TABLE IF NOT EXISTS students(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT)')

      for (let i = 1; i <= 100; i++) {
        const bucket: rs.ValuesBucket = {
          name: `Student ${i}`
        };

        try {
          await _database.insert('students', bucket);
        } catch (err) {
          console.error(`Insert data failed: ${err.code}, ${err.message}`)
          break
        }
      }
      _database.version = 1;
    }

    return _database;
  }

  async getData(offset: number): Promise<Student[]> {
    const res: Student[] = []

    try {
      const db = await this._db;
      let pre = db.querySqlSync(`select * from students LIMIT 10 OFFSET ${offset}`);

      while (pre.goToNextRow()) {
        const name = pre.getString(pre.getColumnIndex('name'))
        res.push({ name })
      }

      pre.close()
    } catch (e) {
      console.error(`getData failed: ${e.code}, ${e.message}`);
    }

    return res
  }
}