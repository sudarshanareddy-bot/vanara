class_name SliceScribe
## Writes files while the game goes on. A disk, or a virus scanner that looks at every new
## file, can take half a second for one of them, and the picture must not wait for that.
## One helper thread does one thing after another, in the order they were given; of two
## jobs with the same name that still wait, only the newer one is done.
##   SliceScribe.later("settings", func(): ...)     the job must not touch the scene
##   SliceScribe.finish()                           before reading, and when the game closes

static var _jobs := {}
static var _lock := Mutex.new()
static var _busy := false
static var _task := -1


static func later(name: String, job: Callable) -> void:
	_lock.lock()
	_jobs.erase(name)
	_jobs[name] = job
	var starts := not _busy
	_busy = true
	_lock.unlock()
	if starts:
		if _task >= 0: # the last helper has nothing left to do: it only signs off
			WorkerThreadPool.wait_for_task_completion(_task)
		_task = WorkerThreadPool.add_task(_work, false, "files")


static func finish() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1


static func _work() -> void:
	while true:
		_lock.lock()
		if _jobs.is_empty():
			_busy = false
			_lock.unlock()
			return
		var name: String = _jobs.keys()[0]
		var job: Callable = _jobs[name]
		_jobs.erase(name)
		_lock.unlock()
		job.call()
