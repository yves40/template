import { useState } from 'react'
import './App.css'

function App() {
  const version ="Dec 09 2026, 1.09";
  const [count, setCount] = useState(0)

  return (
    <>
      <section id="center">
        <div>
          <h1 className="text-2xl font-bold text-red-500 text-center items-center">Get started</h1>
          <h2 className="text-xs text-gray-600 mb-8 text-center items-center">{version}</h2>
          <p className="text-sm text-gray-700 mx-20">
            Template de projet React + Vite + TailwindCSS + Node.js + Express.js. <br />
            Ce projet est conçu pour fournir une base solide pour le développement d'applications web modernes. <br />
            Il intègre les dernières technologies et pratiques de développement pour vous aider à démarrer rapidement.
          </p>
          <p className="text-sm text-gray-700 mx-20">
            Vous pouvez utiliser ce projet comme point de départ pour vos propres applications, en ajoutant vos fonctionnalités et en personnalisant le style selon vos besoins.
          </p>
        </div>
        <button
          type="button"
          className="border border-gray-300 rounded-md px-4 py-2 mt-4 text-sm font-medium text-gray-700
           hover:bg-gray-500 hover:text-white focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-indigo-500"
          onClick={() => setCount((count) => count + 1)}
        >
          Count is {count}
        </button>
      </section>
    </>
  )
}

export default App
