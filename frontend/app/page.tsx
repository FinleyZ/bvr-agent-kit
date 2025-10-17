export default function Home() {
  return (
    <div className="min-h-screen flex flex-col items-center justify-center p-8 bg-gradient-to-b from-gray-50 to-gray-100 dark:from-gray-900 dark:to-gray-800">
      <main className="max-w-4xl w-full text-center space-y-8">
        <h1 className="text-5xl font-bold text-gray-900 dark:text-gray-100">
          BVR Agent Kit
        </h1>

        <p className="text-xl text-gray-600 dark:text-gray-400">
          AI-Powered Template Toolkit for Accelerated Development
        </p>

        <div className="grid md:grid-cols-3 gap-6 mt-12">
          <div className="p-6 bg-white dark:bg-gray-800 rounded-lg shadow-md">
            <h3 className="text-lg font-semibold mb-2">Documentation Agent</h3>
            <p className="text-gray-600 dark:text-gray-400 text-sm">
              Generate comprehensive project docs automatically
            </p>
          </div>

          <div className="p-6 bg-white dark:bg-gray-800 rounded-lg shadow-md opacity-50">
            <h3 className="text-lg font-semibold mb-2">Bug Tracking</h3>
            <p className="text-gray-600 dark:text-gray-400 text-sm">
              Record bugs and build knowledge base (Coming Soon)
            </p>
          </div>

          <div className="p-6 bg-white dark:bg-gray-800 rounded-lg shadow-md opacity-50">
            <h3 className="text-lg font-semibold mb-2">Custom Workflows</h3>
            <p className="text-gray-600 dark:text-gray-400 text-sm">
              Build specialized agent behaviors (Coming Soon)
            </p>
          </div>
        </div>

        <div className="mt-8 text-sm text-gray-500">
          Backend: Spring Boot | Frontend: Next.js 14 | AI: Claude API
        </div>
      </main>
    </div>
  );
}
