# frozen_string_literal: true
class BenefitFormsController < ApplicationController

  def index
    @benefits = Benefits.new
  end

  def download
    begin
      requested_type = params[:type]
      requested_name = params[:name]
  
      allowed_types = {
        "PdfBenefit" => PdfBenefit,
        "CsvBenefit" => CsvBenefit
      }
  
      klass = allowed_types[requested_type]
      raise "Invalid type" unless klass
  
      # Define your base directory
      safe_base = Rails.root.join("storage", "benefits").realpath
  
      # Clean the requested filename — only allow basename (no directory parts)
      sanitized_name = File.basename(requested_name)
  
      # Construct the full path safely
      safe_path = safe_base.join(sanitized_name)
  
      # Double-check the file is inside allowed directory
      unless safe_path.to_s.start_with?(safe_base.to_s)
        raise "Invalid file path"
      end
  
      # Ensure file exists
      raise "File not found" unless File.exist?(safe_path)
  
      file = klass.new(safe_path.to_s)
      send_file safe_path.to_s, disposition: "attachment", filename: sanitized_name
    rescue => e
      Rails.logger.warn("Download blocked or failed: #{e.message}")
      redirect_to user_benefit_forms_path(user_id: current_user.id)
    end
  end

  def upload
    file = params[:benefits][:upload]
    if file
      flash[:success] = "File Successfully Uploaded!"
      Benefits.save(file, params[:benefits][:backup])
    else
      flash[:error] = "Something went wrong"
    end
    redirect_to user_benefit_forms_path(user_id: current_user.id)
  end

end
