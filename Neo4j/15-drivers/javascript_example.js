/**
 * Neo4j JavaScript driver - a complete tour.
 *
 * Install:
 *   npm init -y && npm pkg set type=module && npm install neo4j-driver
 *
 * Run (with the tutorial container up and SampleDataset.cypher loaded):
 *   node javascript_example.js
 *
 * Environment overrides: NEO4J_URI, NEO4J_USER, NEO4J_PASSWORD
 */

import neo4j from 'neo4j-driver'

const URI = process.env.NEO4J_URI || 'bolt://localhost:7687'
const USER = process.env.NEO4J_USER || 'neo4j'
const PASSWORD = process.env.NEO4J_PASSWORD || 'tutorialpass'
const DATABASE = process.env.NEO4J_DATABASE || 'neo4j'

// ---------------------------------------------------------------------------
// Connecting
// ---------------------------------------------------------------------------
// One Driver per application. It owns a connection pool and must be closed on
// shutdown. Creating one per request is the classic mistake.
//
// URI schemes: bolt://, bolt+s://, bolt+ssc://, neo4j://, neo4j+s://

function makeDriver() {
  return neo4j.driver(URI, neo4j.auth.basic(USER, PASSWORD), {
    maxConnectionPoolSize: 50,
    connectionAcquisitionTimeout: 60000,
    maxTransactionRetryTime: 30000,
    // Integers larger than 2^53 lose precision as JS numbers. Leaving this
    // false (the default) gives you neo4j.Integer objects instead - see the
    // "Integers" section below.
    disableLosslessIntegers: false,
  })
}

// ---------------------------------------------------------------------------
// 1. The simple path: executeQuery
// ---------------------------------------------------------------------------
// Added in driver 5.8. Handles the session, transaction, and retries.

async function simpleQuery(driver) {
  const { records, summary } = await driver.executeQuery(
    `
    MATCH (m:Movie)<-[:ACTED_IN]-(p:Person)
    WHERE m.released = $year
    RETURN m.title AS title, collect(p.name) AS cast
    ORDER BY title
    `,
    { year: 1999 },
    { database: DATABASE, routing: neo4j.routing.READ }
  )

  console.log(`\n[1] ${records.length} film(s) from 1999`)
  for (const record of records) {
    console.log(`    ${record.get('title')}: ${record.get('cast').join(', ')}`)
  }
  console.log(`    query ran in ${summary.resultAvailableAfter} ms`)
}

// ---------------------------------------------------------------------------
// 2. Parameters
// ---------------------------------------------------------------------------
// Always parameterize: plan-cache reuse plus injection safety.

async function parameters(driver) {
  const { records } = await driver.executeQuery(
    `
    MATCH (m:Movie)
    WHERE m.released >= $minYear AND m.title IN $titles
    RETURN m.title AS title, m.released AS year
    ORDER BY year
    `,
    { minYear: 1995, titles: ['The Matrix', 'Apollo 13', 'Cast Away', 'Top Gun'] },
    { database: DATABASE }
  )

  console.log('\n[2] parameterized')
  for (const r of records) {
    console.log(`    ${r.get('title')} (${r.get('year')})`)
  }

  // A whole batch as one parameter - one round trip for many rows.
  const rows = [
    { name: 'js-one', score: 1 },
    { name: 'js-two', score: 2 },
    { name: 'js-three', score: 3 },
  ]
  const { summary } = await driver.executeQuery(
    `
    UNWIND $rows AS row
    MERGE (d:JsDemo {name: row.name})
      ON CREATE SET d.score = row.score
    `,
    { rows },
    { database: DATABASE }
  )
  console.log(`    created ${summary.counters.updates().nodesCreated} node(s) in one round trip`)
}

// ---------------------------------------------------------------------------
// 3. Integers - the JavaScript-specific gotcha
// ---------------------------------------------------------------------------
// Neo4j integers are 64-bit; JavaScript numbers are IEEE-754 doubles and lose
// precision above 2^53. The driver therefore returns neo4j.Integer objects by
// default.

async function integers(driver) {
  const { records } = await driver.executeQuery(
    'MATCH (m:Movie) RETURN m.title AS title, m.revenue AS revenue ORDER BY m.revenue DESC LIMIT 3',
    {},
    { database: DATABASE }
  )

  console.log('\n[3] integers')
  for (const r of records) {
    const revenue = r.get('revenue')
    console.log(
      `    ${r.get('title')}: isInt=${neo4j.isInt(revenue)} ` +
        `toNumber=${revenue.toNumber()} toString=${revenue.toString()}`
    )
  }

  // Three ways to handle them:
  //   1. revenue.toNumber()  - safe below 2^53, throws above it
  //   2. revenue.toString()  - always safe, use for IDs
  //   3. driver option disableLosslessIntegers: true - plain numbers, but
  //      silently lossy above 2^53. Only if you know your values are small.
  //   4. driver option useBigInt: true - native BigInt, the modern choice
  console.log(`    Number.MAX_SAFE_INTEGER = ${Number.MAX_SAFE_INTEGER}`)
}

// ---------------------------------------------------------------------------
// 4. Sessions and managed transactions
// ---------------------------------------------------------------------------
// executeWrite/executeRead retry automatically on transient errors, so the
// callback may run MORE THAN ONCE - it must be idempotent.

async function managedTransactions(driver) {
  const session = driver.session({ database: DATABASE })
  try {
    await session.executeWrite(async (tx) => {
      await tx.run(
        `
        MERGE (u:User {name: $user})
        WITH u
        MATCH (m:Movie {title: $title})
        MERGE (u)-[r:RATED]->(m)
          SET r.stars = $stars, r.at = datetime()
        `,
        { user: 'jsdemo', title: 'The Matrix', stars: neo4j.int(5) }
      )
    })

    const top = await session.executeRead(async (tx) => {
      const result = await tx.run(
        `
        MATCH (u:User)-[r:RATED]->(m:Movie)
        RETURN m.title AS title, avg(r.stars) AS avgStars, count(r) AS votes
        ORDER BY avgStars DESC, votes DESC
        LIMIT 5
        `
      )
      // Map inside the transaction - the result is invalid once it closes.
      return result.records.map((r) => ({
        title: r.get('title'),
        avgStars: r.get('avgStars'),
        votes: r.get('votes').toNumber(),
      }))
    })

    console.log('\n[4] managed transactions - top rated')
    for (const row of top) {
      console.log(`    ${row.title}: ${row.avgStars.toFixed(2)} (${row.votes} votes)`)
    }
  } finally {
    await session.close()
  }
}

// ---------------------------------------------------------------------------
// 5. Explicit transactions
// ---------------------------------------------------------------------------

async function explicitTransaction(driver) {
  const session = driver.session({ database: DATABASE })
  try {
    const tx = session.beginTransaction()
    await tx.run("MERGE (:JsDemo {name: 'explicit-a'})")
    await tx.run("MERGE (:JsDemo {name: 'explicit-b'})")
    const result = await tx.run('MATCH (d:JsDemo) RETURN count(d) AS c')
    console.log(
      `\n[5] inside the transaction, ${result.records[0].get('c').toNumber()} JsDemo node(s)`
    )
    await tx.commit()

    // Rollback
    const tx2 = session.beginTransaction()
    try {
      await tx2.run("CREATE (:JsDemo {name: 'rolled-back'})")
      throw new Error('simulated failure')
    } catch {
      await tx2.rollback()
      console.log('    rolled back after a simulated failure')
    }
  } finally {
    await session.close()
  }
}

// ---------------------------------------------------------------------------
// 6. Result types
// ---------------------------------------------------------------------------
// Neo4j -> JavaScript:
//   INTEGER  -> neo4j.Integer (or BigInt / number, see above)
//   FLOAT    -> number          STRING  -> string        BOOLEAN -> boolean
//   LIST     -> Array           MAP     -> object
//   NODE     -> neo4j.types.Node          RELATIONSHIP -> ...Relationship
//   PATH     -> neo4j.types.Path
//   DATE etc -> neo4j.types.Date/DateTime/LocalDateTime/Duration
//   POINT    -> neo4j.types.Point

async function resultTypes(driver) {
  const { records } = await driver.executeQuery(
    `
    MATCH (p:Person {name: $name})-[r:ACTED_IN]->(m:Movie)
    RETURN p, r, m,
           m {.title, .released, genres: [(m)-[:IN_GENRE]->(g:Genre) | g.name]} AS projection
    ORDER BY m.released
    LIMIT 1
    `,
    { name: 'Keanu Reeves' },
    { database: DATABASE }
  )

  console.log('\n[6] result types')
  const record = records[0]
  const node = record.get('p')
  const rel = record.get('r')

  console.log(`    node labels=${node.labels} name=${node.properties.name}`)
  console.log(`    rel type=${rel.type} roles=${rel.properties.roles}`)
  console.log(`    projection=${JSON.stringify(record.get('projection'))}`)

  // A record can be turned into a plain object
  console.log(`    keys=${record.keys}`)

  // Temporal
  const { records: users } = await driver.executeQuery(
    'MATCH (u:User) RETURN u.name AS name, u.joined AS joined ORDER BY joined LIMIT 1',
    {},
    { database: DATABASE }
  )
  const joined = users[0].get('joined')
  console.log(`    ${users[0].get('name')} joined ${joined} -> JS ${joined.toString()}`)
}

// ---------------------------------------------------------------------------
// 7. Streaming
// ---------------------------------------------------------------------------
// executeQuery buffers everything. For large results, subscribe to the stream.

async function streaming(driver) {
  const session = driver.session({ database: DATABASE })
  console.log('\n[7] streaming')
  try {
    let count = 0
    const result = session.run('MATCH (m:Movie) RETURN m.title AS title ORDER BY title')
    for await (const record of result) {
      count += 1
      void record
    }
    console.log(`    streamed ${count} rows`)
  } finally {
    await session.close()
  }
}

// ---------------------------------------------------------------------------
// 8. Batched writes
// ---------------------------------------------------------------------------

async function batchedWrite(driver) {
  const rows = Array.from({ length: 2000 }, (_, i) => ({ id: i + 1, value: (i + 1) * (i + 1) }))
  const batchSize = 500
  const session = driver.session({ database: DATABASE })

  try {
    for (let start = 0; start < rows.length; start += batchSize) {
      const chunk = rows.slice(start, start + batchSize)
      await session.executeWrite((tx) =>
        tx.run(
          `
          UNWIND $rows AS row
          MERGE (n:JsBatch {id: row.id})
            SET n.value = row.value
          `,
          { rows: chunk }
        )
      )
    }
  } finally {
    await session.close()
  }

  const { records } = await driver.executeQuery(
    'MATCH (n:JsBatch) RETURN count(n) AS c',
    {},
    { database: DATABASE }
  )
  console.log(`\n[8] batched write created ${records[0].get('c').toNumber()} nodes`)
}

// ---------------------------------------------------------------------------
// 9. Error handling
// ---------------------------------------------------------------------------

async function errorHandling(driver) {
  console.log('\n[9] error handling')

  await driver.executeQuery(
    'CREATE CONSTRAINT js_demo_unique IF NOT EXISTS FOR (d:JsUnique) REQUIRE d.name IS UNIQUE',
    {},
    { database: DATABASE }
  )
  await driver.executeQuery("MERGE (:JsUnique {name: 'only-one'})", {}, { database: DATABASE })

  try {
    await driver.executeQuery("CREATE (:JsUnique {name: 'only-one'})", {}, { database: DATABASE })
  } catch (err) {
    console.log(`    caught ${err.code}`)
  }

  try {
    await driver.executeQuery('MATCH (n RETURN n', {}, { database: DATABASE })
  } catch (err) {
    console.log(`    caught ${err.code}`)
  }

  // Error code shape: Neo.<Classification>.<Category>.<Title>
  //   Neo.ClientError.*     your fault - do NOT retry
  //   Neo.TransientError.*  retryable - managed transactions do this for you
  //   Neo.DatabaseError.*   server fault
}

// ---------------------------------------------------------------------------
// 10. Summary and counters
// ---------------------------------------------------------------------------

async function summaries(driver) {
  const { summary } = await driver.executeQuery(
    "MERGE (d:JsDemo {name: 'summary-demo'}) SET d.touched = datetime()",
    {},
    { database: DATABASE }
  )
  const counters = summary.counters.updates()
  console.log('\n[10] counters')
  console.log(`    nodesCreated=${counters.nodesCreated} propertiesSet=${counters.propertiesSet}`)
  console.log(
    `    availableAfter=${summary.resultAvailableAfter}ms consumedAfter=${summary.resultConsumedAfter}ms`
  )
  for (const n of summary.notifications || []) {
    console.log(`    notification: ${n.title}`)
  }
}

// ---------------------------------------------------------------------------
// Cleanup
// ---------------------------------------------------------------------------

async function cleanup(driver) {
  await driver.executeQuery(
    'MATCH (n) WHERE n:JsDemo OR n:JsBatch OR n:JsUnique DETACH DELETE n',
    {},
    { database: DATABASE }
  )
  await driver.executeQuery(
    "MATCH (u:User {name: 'jsdemo'}) DETACH DELETE u",
    {},
    { database: DATABASE }
  )
  await driver.executeQuery('DROP CONSTRAINT js_demo_unique IF EXISTS', {}, { database: DATABASE })
  console.log('\ncleaned up')
}

// ---------------------------------------------------------------------------

async function main() {
  const driver = makeDriver()
  try {
    await driver.verifyConnectivity()
    console.log(`connected to ${URI} as ${USER}`)

    await simpleQuery(driver)
    await parameters(driver)
    await integers(driver)
    await managedTransactions(driver)
    await explicitTransaction(driver)
    await resultTypes(driver)
    await streaming(driver)
    await batchedWrite(driver)
    await errorHandling(driver)
    await summaries(driver)
    await cleanup(driver)
  } catch (err) {
    if (err.code === 'ServiceUnavailable') {
      console.error(`could not reach Neo4j at ${URI}. Is the container running?`)
      console.error('  cd Neo4j/00-setup && docker compose up -d')
    } else {
      throw err
    }
  } finally {
    await driver.close()
  }
}

main()
