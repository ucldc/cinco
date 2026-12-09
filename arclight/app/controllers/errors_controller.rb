class ErrorsController < ApplicationController
    def not_found
        render "errors/not_found", formats: [ :html ], status: :not_found
    end
end
